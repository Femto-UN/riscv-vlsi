# Resultados de las simulaciones

Todas las simulaciones del repositorio se corrieron con **Icarus Verilog 12.0**, **13.0** (la versión estable más reciente) y **14.0 devel** (la que trae el OSS CAD Suite actual), con cocotb 2.1. Los resultados son iguales con las tres versiones.

Cada objetivo `make ver...` abre GTKWave con las señales ya puestas (archivo `.gtkw` de la carpeta).

## Procesador mejorado (`vlsi/tinytapeout/`)

| Comando | Resultado | Formas de onda |
|---|---|---|
| `make sim` | `Hello World` por la UART; el testbench revisa el texto y termina en 97 003 ciclos | `make ver` |
| `make cocotb` | 10/10 pruebas PASS | `make ver_cocotb` |
| `make sintesis` | Netlist con celdas de SkyWater 130 nm: 7089 celdas y 74 976 µm² con Yosys 0.71 (unas 10 300 celdas y 77 800 µm² con Yosys 0.33). Detalle en el [capítulo 6](../docs/guide/06_sintesis.md) | — |
| `make sim_post` | El netlist sintetizado envía `Hello World` y termina en los mismos 97 003 ciclos que el RTL | `make ver_post` |
| `make tt_um_femto` | Netlist post-layout del chip fabricado; termina en 95 313 ciclos (unos 9 min); aquí el testbench solo cuenta caracteres. La UART repite caracteres, que es el defecto conocido de la UART del chip fabricado. | `make ver_gl` |

`make sintesis` y `make sim_post` usan la librería de celdas de sky130: la del PDK si está instalado ([sección 1.8 de la guía](../docs/guide/01_instalacion.md#18-entorno-de-tiny-tapeout-gds)) o, si no, la descargan solos (13 MB) la primera vez.

## Periféricos (`vlsi/tinytapeout/cores/`)

`make` en `cores/` corre las 11 simulaciones y muestra una línea por cada una ([capítulo 5](../docs/guide/05_perifericos.md)):

| Carpeta | Comando | Resultado |
|---|---|---|
| `mult/` | `make sim` · `make sim_per` | `OK: 0x55 x 0x33 = 0x000010ef` · `OK: el periférico leyó 5 x 15 = 75` |
| `div/` | `make sim` · `make sim_per` | `OK: 0xC86C / 0xCA = 0x000000fe` · `OK: el periférico leyó 240 / 15 = 16` |
| `mult_ASM/` | `make sim` · `make sim_control` | `OK: 0xF7 x 0x7F = 0x00007a89` · `OK: la FSM llegó a END (done = 1)` |
| `divider_ASM/div_16/` | `make sim` · `make sim_control` | `OK: 0x95EC / 0xCA = 0x00be` · `OK: la FSM llegó a END1 (DONE = 1)` |
| `divider_ASM/` | `make sim_per` | `OK: el periférico leyó 10 / 4 = 2` |
| `dpRAM/` | `make sim_per` | `OK: el puerto B leyó 3333` |
| `spi_flash/` | `make sim` | `la flash recibió el comando 0x01 (se esperaba 0x03)`: error real del controlador del femtoRV original, que la simulación encuentra a propósito ([sección 5.8](../docs/guide/05_perifericos.md)) |

## Ejemplos (`ejemplos/`)

| Carpeta | Comando | Resultado |
|---|---|---|
| `cocotb_contador/` | `make` | 3/3 pruebas PASS |
| `sintesis_contador/` | `make generica` · `make sky130` | 22 celdas genéricas · 28 celdas de sky130 y 284 µm² con Yosys 0.71 (con `ANCHO=8`) |

## Diseño fabricado (`femto_UN_fabricated/`)

| Carpeta | Comando | Resultado |
|---|---|---|
| `test/` | `make` | 1/1 prueba PASS (prueba de la plantilla de Tiny Tapeout) |
| `verification/` | `make all` | 74/98 PASS, igual con Icarus 12 y 13. De los 24 fallos, 21 son defectos del silicio que la suite documenta y 3 no tienen defecto asociado (lectura y escritura de palabras en la RAM SPI). El detalle sale con `make report`. |

## Cambios para Icarus Verilog 13

Icarus 13 ya no acepta usar una señal antes de su declaración. El núcleo FemtoRV32 y `femto.v` usaban varias señales (`instr`, `cycles`, `writeBack`, `LOAD_data`, `cs`, `spi_ram_rbusy`, `dpram_dout`, …) antes de declararlas. Se movieron esas declaraciones al inicio de cada módulo:

- `wire x = expresión;` pasa a ser `wire x;` al inicio del módulo y `assign x = expresión;` en su lugar original.
- `reg x;` se mueve al inicio del módulo.

Las declaraciones adelantadas quedan entre los comentarios `Declaraciones adelantadas` y `Fin de declaraciones adelantadas`. El circuito no cambia: Yosys (`prep -flatten`) produce el mismo netlist RTL antes y después del cambio, y las simulaciones terminan en el mismo número de ciclos.

Archivos: `femto_UN_fabricated/src/{femto.v, femtorv32_quark.v}` y `vlsi/femto_UN/src/{femto.v, femtorv32_quark_un_irq.v}`.

## Otras correcciones

| Archivo | Problema | Cambio |
|---|---|---|
| `femto_UN_fabricated/verification/Makefile` | Las pruebas de SoC no compilaban: la suite estaba junto a la versión mejorada y verifica el diseño fabricado | La suite se movió junto al diseño fabricado y lee `../src` |
| `vlsi/tinytapeout/tt_um_femto_TB.v` | `make tt_um_femto` simulaba la netlist del chip fabricado (dos buses SPI) con las conexiones del bus único | Con `USE_POWER_PINS` (solo en `make tt_um_femto`) usa las conexiones de dos buses |
| `vlsi/tinytapeout/tt_um_femto_TB.v` | El decodificador de la UART del testbench usaba 224 ciclos por bit; la UART usa 208 | 208 ciclos por bit; ahora el testbench lee bien la UART en el RTL y en las netlists |
| `vlsi/tinytapeout/Makefile` | La síntesis dependía del flujo de OpenLane 1 y de scripts que ya no estaban | `make sintesis` con Yosys y la librería sky130 del PDK; `make sim_post` simula ese netlist |
| `vlsi/femto_UN/src/uart.v`, `MappedSPIBus.v` | Registros sin reset que en la simulación post-síntesis arrancaban en X | Reset agregado (no cambia el funcionamiento) |
| `cores/divider_ASM/div_16/control_div.v` | Usaba la señal `start`, que no existe | Se usa la entrada `init_in` |
| `cores/*` (`sim_control`) | Faltaba el testbench de la máquina de estados | Nuevos `control_mult_TB.v` y `control_div_TB.v` |
| `cores/dpRAM/` | El Makefile apuntaba a archivos que no existen | Usa `perip_dpram.v` y `dpram.v`, con el nuevo `perip_dpram_TB.v` |

## Cambiar de versión de Icarus

Lo que compila una versión de Icarus no lo ejecuta la otra (`VVP input file 12.0 can not be run with run time version 13.0`). Después de cambiar de versión se borra lo compilado con `make clean` en la carpeta de la simulación.
