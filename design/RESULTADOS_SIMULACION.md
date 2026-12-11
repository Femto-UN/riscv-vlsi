# Resultados de las simulaciones con Icarus Verilog 12 y 13

Todas las simulaciones del repositorio se corrieron con **Icarus Verilog 12.0** y **Icarus Verilog 13.0** (la versión estable más reciente, la que trae el OSS CAD Suite actual), con cocotb 2.1. Los resultados son iguales con las dos versiones.

## Resultados

| Carpeta | Comando | Resultado (12 y 13) |
|---|---|---|
| `vlsi/tinytapeout/` | `make sim` | `Hello World` por la UART; termina en 102 342 ciclos |
| `vlsi/tinytapeout/` | `make cocotb` | 10/10 pruebas PASS |
| `vlsi/tinytapeout/` | `make tt_um_femto` | Netlist post-layout del chip fabricado; termina en 98 446 ciclos (tarda unos 9 min). La UART repite caracteres, que es el defecto conocido de la UART del chip fabricado. |
| `vlsi/femtoRV/` | `make sim` | `Hello World`, `Op`, `R=`; termina en 162 092 ciclos |
| `femto_UN_fabricated/test/` | `make` | 1/1 prueba PASS |
| `vlsi/femto_UN/test/` | `make all` | 81/98 PASS. De los 17 fallos, 14 son defectos del silicio que la suite documenta y 3 no tienen defecto asociado (lectura y escritura de palabras en la RAM SPI). El detalle sale con `make report`. |
| `vlsi/*/cores/div/` | `make sim`, `make sim_per` | Terminan sin errores |
| `vlsi/*/cores/mult/` | `make sim`, `make sim_per` | Terminan sin errores |
| `vlsi/femtoRV/cores/mult_ASM/` | `make sim` | Termina sin errores |
| `vlsi/tinytapeout/cores/mult_ASM/` | `make iversim`, `make simcontrol` | Terminan sin errores; `simcontrol` imprime `OK` |
| `vlsi/*/cores/divider_ASM/` | `make iversim` | Termina sin errores |
| `vlsi/*/cores/divider_ASM/div_16/` | `make iversim`, `make simcontrol` | Terminan sin errores; `simcontrol` imprime `OK` |
| `vlsi/*/cores/dpRAM/` | `make iversim` | Imprime `OK: el puerto B leyó 3333` |
| `vlsi/femtoRV/cores/spi_flash/` | `make -f Makefile.lattice sim` | Termina sin errores |

`vlsi/*` indica que la carpeta existe tanto en `femtoRV/` como en `tinytapeout/`.

## Cambios realizados

### Declarar antes de usar (Icarus 13)

Icarus 13 ya no acepta usar una señal antes de su declaración. El núcleo FemtoRV32 y `femto.v` usaban varias señales (`instr`, `cycles`, `writeBack`, `LOAD_data`, `cs`, `spi_ram_rbusy`, `dpram_dout`, …) antes de declararlas. Se movieron esas declaraciones al inicio de cada módulo:

- `wire x = expresión;` pasa a ser `wire x;` al inicio del módulo y `assign x = expresión;` en su lugar original.
- `reg x;` se mueve al inicio del módulo.

Las declaraciones adelantadas quedan entre los comentarios `Declaraciones adelantadas` y `Fin de declaraciones adelantadas`. El circuito no cambia: Yosys (`prep -flatten`) produce el mismo netlist RTL antes y después del cambio, y las simulaciones terminan en el mismo número de ciclos.

Archivos: `femto_UN_fabricated/src/{femto.v, femtorv32_quark.v}`, `vlsi/femto.v`, `vlsi/tinytapeout/femto.v`, `vlsi/femto_UN/src/{femto.v, femtorv32_quark.v, femtorv32_quark_un.v, femtorv32_quark_un_irq.v}` y `vlsi/femtoRV/OpenLane/src/` (los mismos cuatro).

Las copias de `cores/cpu/` no se modificaron porque ningún Makefile las usa.

### Errores que ya existían con Icarus 12

| Archivo | Problema | Cambio |
|---|---|---|
| `vlsi/femto_UN/test/Makefile` | Las pruebas de SoC no compilaban: `../src` tiene la versión con bus SPI único y la suite verifica el diseño fabricado | Las fuentes se toman de `femto_UN_fabricated/src` (otra carpeta con `make all SRC=<ruta>`) |
| `vlsi/femtoRV/femto_TB.v` | El programa repite su salida sin parar, la UART nunca queda en silencio y la simulación terminaba siempre en TIMEOUT | Termina cuando la UART envía los 18 bytes de la respuesta (`BYTES_OBJETIVO`) |
| `vlsi/tinytapeout/tt_um_femto_TB.v` | `make tt_um_femto` simula la netlist del chip fabricado (dos buses SPI) con las conexiones del bus único y terminaba en TIMEOUT | Con `USE_POWER_PINS` (solo en `make tt_um_femto`) usa las conexiones de dos buses y 208 ciclos por bit de UART |
| `cores/divider_ASM/div_16/control_div.v` | Usaba la señal `start`, que no existe | Se usa la entrada `init_in` |
| `cores/*/Makefile` (`simcontrol`) | Faltaba el testbench `control_TB.v` | Nuevos `control_mult_TB.v` y `control_div_TB.v` |
| `cores/dpRAM/Makefile` | Apuntaba a archivos que no existen | Usa `perip_dpram.v` y `dpram.v`, con el nuevo `perip_dpram_TB.v` |
| `femtoRV/cores/mult_ASM/Makefile` | `sim_per` usaba archivos que no existen en esa carpeta | Se quitó el objetivo; el periférico se simula en `cores/mult` |

### Orden

- `cores/.gitignore`: los `a.out`, `.vvp`, `.vcd`, `simulation/` y `build/` que generan las simulaciones de los periféricos ya no se suben a git.
- `vlsi/femto_UN/test/.gitignore`: ignora `__pycache__/`.

## Cambiar de versión de Icarus

Lo que compila una versión de Icarus no lo ejecuta la otra (`VVP input file 12.0 can not be run with run time version 13.0`). Después de cambiar de versión se borra lo compilado con `make clean` en la carpeta de la simulación.
