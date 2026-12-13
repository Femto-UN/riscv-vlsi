# 7. Implementación en la FPGA Tang Primer 20K

Una **FPGA** es un chip reconfigurable: tiene miles de bloques lógicos (LUT), flip-flops y cables programables, y un archivo de configuración (el **bitstream**) decide qué circuito forman. El mismo Verilog que se simuló y se sintetizó se carga en ella y corre en hardware real, con memorias y terminal de verdad, antes de mandar a fabricar el chip.

**Antes de empezar:** OSS CAD Suite instalado y la placa conectada ([sección 1.9](01_instalacion.md#19-conectar-la-tang-primer-20k)), con el **switch 1 del DIP en ON**. Capítulos 2 y 6.

## Contenido

1. [El flujo abierto para la Tang](#71-el-flujo-abierto-para-la-tang)
2. [Primer ejemplo: LED blink](#72-primer-ejemplo-led-blink)
3. [El femto_UN en la FPGA](#73-el-femto_un-en-la-fpga)
4. [Compilar y leer el reporte](#74-compilar-y-leer-el-reporte)
5. [Cargar y comprobar solo con la Tang](#75-cargar-y-comprobar-solo-con-la-tang)
6. [El montaje completo: flash, RAM y UART](#76-el-montaje-completo-flash-ram-y-uart)
7. [Con Gowin EDA](#77-con-gowin-eda)
8. [Problemas frecuentes](#78-problemas-frecuentes)

---

## 7.1 El flujo abierto para la Tang

```text
Verilog ──► Yosys ──────────► nextpnr-himbaechel ──► gowin_pack ──► openFPGALoader ──► FPGA
  .v      synth_gowin          place & route          bitstream       carga por USB
          (LUT, flip-flops)    (pines: .cst)          (.fs)           (SRAM o flash)
```

| Paso | Herramienta | Qué hace |
|---|---|---|
| Síntesis | Yosys (`synth_gowin`) | Como en el capítulo 6, pero las celdas son las de la FPGA: LUT de 4 entradas, flip-flops, sumadores (`ALU`) y el PLL |
| *Place & route* | nextpnr-himbaechel | Ubica cada celda en un lugar del chip, las une por los cables programables y revisa que el diseño alcance la frecuencia pedida. Los pines salen del archivo `.cst` |
| Bitstream | gowin_pack (proyecto Apicula) | Convierte el resultado en el archivo `.fs` que entiende la FPGA |
| Carga | openFPGALoader | Lo envía a la placa por el USB (JTAG) |

Las cuatro vienen en el OSS CAD Suite: no hace falta el software del fabricante.

---

## 7.2 Primer ejemplo: LED blink

El ejemplo del capítulo 1 ([`design/fpga_tang20k/led_blink/`](../../design/fpga_tang20k/led_blink/)) usa exactamente este flujo:

```bash
cd ~/riscv-vlsi/design/fpga_tang20k/led_blink
make detect      # debe mostrar GW2A(R)-18(C)
make prog        # síntesis, place & route, bitstream y carga
```

Su `Makefile` tiene una regla por paso, en el mismo orden del diagrama:

```make
$(BUILD)/$(TOP).json:        yosys -p "read_verilog ...; synth_gowin -top $(TOP) -json $@"
$(BUILD)/$(TOP)_pnr.json:    nextpnr-himbaechel --json ... --device GW2A-LV18PG256C8/I7 --vopt cst=...
$(FS):                       gowin_pack -d $(FAMILY) -o $@ $<
prog:                        openFPGALoader -b tangprimer20k -m $<
```

`make prog` carga el diseño en la **SRAM** de la FPGA: se pierde al apagar. `make flash` lo graba en la flash de configuración de la placa y queda permanente. El [README del ejemplo](../../design/fpga_tang20k/led_blink/README.md) explica el diseño y cómo usar la carpeta como plantilla.

---

## 7.3 El femto_UN en la FPGA

[`design/vlsi/femto_UN/fpga/`](../../design/vlsi/femto_UN/fpga/) pone el procesador en la placa. El RTL es el mismo de los capítulos 2 a 6 (`design/vlsi/femto_UN/src/`); lo que cambia es el **top**, [`top_tang20k.v`](../../design/vlsi/femto_UN/fpga/top_tang20k.v), que lo adapta a la placa:

| Parte del top | Qué hace |
|---|---|
| **PLL** (`rPLL`) | La placa tiene un reloj de 27 MHz; el PLL lo convierte en 24 MHz, el mismo de la simulación con cocotb. Con 24 MHz la UART trabaja a 115 200 baudios |
| **Reset** | Al configurar la FPGA y con el botón S0. Un contador hace que el reset dure unos 22 ms después de soltar el botón, así los rebotes del botón dan un solo reset |
| **IRQ** | El botón S1, con antirrebote (~11 ms): cada pulsación da una sola interrupción |
| **Bus SPI** | SCK, MOSI y MISO para la flash y la RAM externas, con un chip select para cada una. `SPI_DIV = 400` lo baja a 30 kHz para que también funcione con un ESP32 que emula la flash por software |
| **LEDs** | 0: LED del procesador · 1: latido · 2: acceso a la RAM · 3: acceso a la flash |

Los pines están en [`tang20k.cst`](../../design/vlsi/femto_UN/fpga/tang20k.cst): el bus y la UART van por el conector PMOD0 del Dock, los botones son S0 y S1, y los LEDs, los cuatro del Dock.

---

## 7.4 Compilar y leer el reporte

```bash
cd ~/riscv-vlsi/design/vlsi/femto_UN/fpga
make bitstream_oss
```

Tarda unos **4 minutos** (casi todo es el *place & route*). La terminal muestra el avance de nextpnr; también queda en `build_oss/nextpnr.log`. Termina con el bitstream:

```text
-rw-r--r-- 1 ... 4618824 ... build_oss/femto_tang20k.fs
```

Los avisos `UserWarning: Numpy is not available, performance will be degraded` (también `Msgspec` y `fastcrc`) son de `gowin_pack` y no afectan el bitstream.

**Cuánto ocupa y a qué velocidad puede ir:**

```bash
grep -A12 "Device utilisation" build_oss/nextpnr.log | head -n 14
grep "Max frequency" build_oss/nextpnr.log | tail -n 1
```

```text
Info:                   LUT4:    6154/  20736    29%
...
Info:                    DFF:    1648/  15552    10%
Info: Max frequency for clock 'clk': 42.28 MHz (PASS at 24.00 MHz)
```

| Recurso | Usado | Disponible | |
|---|---|---|---|
| LUT de 4 entradas | 6 154 | 20 736 | 29 % |
| Flip-flops | 1 648 | 15 552 | 10 % |
| Frecuencia máxima | 42,3 MHz | se piden 24 MHz | `PASS` |

- **Ocupación:** el procesador usa menos de un tercio de la FPGA; queda espacio para periféricos (capítulo 5).
- **Flip-flops:** son casi los mismos 1 540 del chip (capítulo 6) más los del top: el contador del reset, el antirrebote y los LEDs.
- **Frecuencia:** el camino más lento entre dos flip-flops permite hasta 42 MHz; como el reloj es de 24 MHz, el diseño cumple los tiempos con margen. Si dijera `FAIL`, el procesador podría fallar en la placa aunque funcione en simulación.

> **OSS CAD Suite y Gowin no dan lo mismo.** Con Gowin EDA el mismo diseño usa unas 2 600 LUT (13 %, reporte en [`reports/`](../../design/vlsi/femto_UN/fpga/reports/)): la herramienta del fabricante optimiza mejor la lógica para su propio chip. Los flip-flops sí coinciden (unos 1 610), porque son los registros del diseño.

---

## 7.5 Cargar y comprobar solo con la Tang

Con la placa conectada a WSL (`usbipd attach ...`, sección 1.9):

```bash
make prog_oss
```

![Carga del femto_UN en la SRAM de la FPGA](img/cap07/01_prog_oss.png)

Sin memorias conectadas el procesador no tiene programa, pero los LEDs ya dicen bastante:

| LED | Qué se ve | Qué comprueba |
|---|---|---|
| 1 (latido) | Parpadea, cerca de una vez por segundo | El PLL da 24 MHz y la FPGA corre el diseño (el LED es el bit 23 de un contador: 24 MHz / 2²⁴ ≈ 1,4 Hz) |
| 3 (flash) | Encendido | El procesador sale del reset y pide instrucciones a la flash sin parar |
| 0 y 2 | Apagados | Sin programa, no llega a usar la RAM ni su LED |

![El femto_UN en la Tang: LED 3 encendido (flash) y LED 1 en el momento en que se apaga](img/cap07/02_placa.jpg)

`make prog_oss` carga en SRAM (se pierde al apagar); `make flash_oss` lo deja grabado en la placa.

---

## 7.6 El montaje completo: flash, RAM y UART

Para que el procesador corra un programa hacen falta sus memorias externas y una terminal:

| Elemento | Papel |
|---|---|
| Flash SPI | Guarda el programa y lo entrega con el comando `03h`. Puede ser la ZD25WQ16B de la placa femto_UN tester o, **si no se cuenta con una flash**, un ESP32-C6 que la emula por software |
| FM25V02 | La RAM SPI de 32 KiB, la misma del chip y de la simulación |
| Adaptador FTDI | La UART a 115 200 baudios hacia el computador |

La tabla de conexiones (pines del PMOD0, de la placa tester, del ESP32 y de la RAM) y los detalles del montaje están en el [README de la carpeta](../../design/vlsi/femto_UN/fpga/README.md). Los pasos:

1. **El programa:** lo genera la prueba 10 de cocotb ([capítulo 4](04_cocotb.md)): `make cocotb` en `design/vlsi/tinytapeout` deja `build/cocotb/programa_fpga.bin`.
2. **La flash**, según el montaje:
   - **Flash de la placa tester:** con un programador CH341A en el conector J5 de la placa, `make flash` rellena el programa hasta 2 MB y lo graba con flashrom.
   - **ESP32-C6:** `make esp-upload` compila y carga el emulador de flash (necesita `arduino-cli`, sección 1.7). `esp32_flash_emu/firmware.h` ya trae el programa; `make esp-firmware` lo vuelve a generar. En WSL, el ESP32 se pasa con `usbipd` como la Tang, con su propio identificador.
3. **La FPGA:** `make bitstream_oss` y `make prog_oss`.
4. **La terminal:** `minicom -b 115200 -D /dev/ttyUSB0` y presionar S0.

Lo que se ve:

```text
femto_UN FPGA
Hello World
Esperando IRQ...
IRQ 1
IRQ 2
```

Cada pulsación de S1 imprime `IRQ n` y cambia el LED 0. Es el mismo programa y la misma salida que la prueba `test_programa_fpga` del capítulo 4, ahora en hardware. Los resultados, las capturas y los problemas que aparecieron en esa prueba están en [`hardware_tests/fpga_tang20k_v2/`](../../hardware_tests/fpga_tang20k_v2/).

---

## 7.7 Con Gowin EDA

El mismo diseño también se compila con la herramienta del fabricante (sección 1.7, necesita una cuenta gratuita de Gowin):

```bash
make bitstream      # gw_sh con build.tcl: síntesis, place & route y bitstream de Gowin
make prog
```

Gowin genera reportes más detallados de ocupación, tiempos y pines (los de [`reports/`](../../design/vlsi/femto_UN/fpga/reports/)) y suele ocupar menos LUT. El flujo abierto no necesita instalar ni registrarse, y es el mismo para todos los ejemplos de la guía.

---

## 7.8 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `unable to open ftdi device` | La placa no está en WSL: repetir el `usbipd attach` (sección 1.9) y comprobar con `lsusb \| grep 0403`. |
| La carga se queda en `Erase SRAM` o dice `FAIL` | El switch 1 del DIP debe estar en ON (abajo). |
| `make bitstream_oss` parece colgado | El *place & route* tarda unos minutos; el avance se ve en `build_oss/nextpnr.log`. |
| `Max frequency ... FAIL at 24.00 MHz` | El diseño no alcanza el reloj pedido: revisar el camino más lento en el reporte de nextpnr o bajar la frecuencia del PLL. |
| El LED 1 no parpadea después de cargar | El diseño no está corriendo: volver a cargar con `make prog_oss` y revisar que la carga termine en `DONE`. |
| No sale nada por la UART con el montaje completo | Revisar que el LED 3 parpadee (el procesador lee la flash) y que la flash tenga el programa: con flashrom, `sudo flashrom -p ch341a_spi -r leida.bin` y los primeros bytes deben ser `13 00 00 00`; con el ESP32, su monitor serie muestra `Primeros bytes: 13 00 00 00`. Presionar S0 después de abrir `minicom`. |
| `UserWarning: Numpy is not available` | Aviso de `gowin_pack`; no afecta el bitstream. |
