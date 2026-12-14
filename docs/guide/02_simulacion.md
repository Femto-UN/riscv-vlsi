# 2. Simulación con Icarus Verilog

Simular es hacer funcionar el procesador dentro del computador, ciclo de reloj a ciclo de reloj, sin fabricarlo. Así se prueba el diseño antes de llevarlo a una FPGA o a un chip, y se puede ver cualquier señal interna, cosa imposible en el hardware real.

**Antes de empezar:** OSS CAD Suite instalado ([capítulo 1](01_instalacion.md)).

## Contenido

1. [Qué se simula](#21-qué-se-simula)
2. [Primera simulación: Hello World](#22-primera-simulación-hello-world)
3. [Qué hace `make sim`](#23-qué-hace-make-sim)
4. [El testbench por partes](#24-el-testbench-por-partes)
5. [El programa que ejecuta el procesador](#25-el-programa-que-ejecuta-el-procesador)
6. [Ejercicio: cambiar el mensaje](#26-ejercicio-cambiar-el-mensaje)
7. [Otras simulaciones](#27-otras-simulaciones)
8. [Problemas frecuentes](#28-problemas-frecuentes)

---

## 2.1 Qué se simula

El procesador (femto_UN, un RISC-V RV32I) es el **DUT** (*Design Under Test*, diseño bajo prueba). Solo no hace nada: necesita reloj, reset, una memoria de donde leer el programa y alguien que reciba lo que envía. Eso lo pone el **testbench**, un archivo de Verilog que no se fabrica y solo existe para la simulación.

```mermaid
flowchart LR
    subgraph TB["Testbench: tt_um_femto_TB.v"]
        R["Reloj 25 MHz<br/>y reset"]
        F["Flash SPI<br/>(spiflash.v)<br/>programa"]
        M["RAM SPI<br/>(spiram.v)<br/>FM25V02"]
        L["Receptor UART<br/>(tb_limite.v)<br/>revisa el texto"]
        subgraph DUT["DUT: tt_um_femto (femto_UN)"]
            CPU["CPU RV32I"] --- BUS["MappedSPIBus"]
            CPU --- U["UART"]
        end
        R --> DUT
        BUS <-->|"bus SPI único"| F
        BUS <-->|"bus SPI único"| M
        U -->|"TXD"| L
    end
```

| Parte | Archivo | Qué hace |
|---|---|---|
| DUT | `design/vlsi/femto_UN/src/*.v` | El procesador con su bus SPI y su UART: el mismo Verilog que va a la FPGA y al chip |
| Flash SPI | `tinytapeout/cores/sim_spi_flash/spiflash.v` | Modelo de una memoria flash; al empezar carga el programa desde `firmware_flash.hex` |
| RAM SPI | `tinytapeout/cores/sim_spi_ram/spiram.v` | Modelo de la RAM FM25V02 (32 KiB) que lleva la placa |
| Receptor UART | `sim_common/tb_limite.v` | Lee la línea TXD como lo haría un computador, revisa el texto y termina la simulación |

Los modelos de las memorias se comportan como los chips reales (comandos SPI, tiempos), pero no se fabrican.

---

## 2.2 Primera simulación: Hello World

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make sim
```

La salida tiene cinco partes:

![Salida de make sim](img/cap02/01_make_sim.png)

| Línea | Qué significa |
|---|---|
| `iverilog -o .../sim.vvp -DBENCH ... tt_um_femto_TB.v ...` | **Compilación.** Icarus lee todos los archivos de Verilog, revisa que no tengan errores y arma un ejecutable de simulación (`sim.vvp`). |
| `vvp .../sim.vvp +vcd=...` | **Ejecución.** `vvp` corre la simulación ciclo a ciclo. |
| `VCD info: dumpfile ... opened for output.` | Se abrió el archivo de formas de onda (`.vcd`), donde se guardan las señales para verlas después en GTKWave. |
| `VCD warning: array word ... will conflict with an escaped identifier.` | Aviso de Icarus por guardar memorias (el banco de registros y la RAM) en el VCD. Es normal y no afecta nada. |
| `Hello WorldHello WorldH` | Lo que el procesador envía por la UART (lo imprime `femto.v`). El programa repite la frase sin parar hasta que la simulación termina. |
| `[tb_limite] OK: llegó "Hello World" (22 caracteres en total), terminó en 97003 ciclos` | **El resultado.** Llegó el texto esperado; la simulación terminó sola. |
| `Formas de onda: /tmp/.../tt_um_femto_TB.vcd (make ver)` | Dónde quedó el VCD. `make ver` lo abre en GTKWave ([capítulo 3](03_gtkwave.md)). |

La simulación **termina sola**: cuando llegan los 11 caracteres de `Hello World` espera 50 000 ciclos más (para que se vea lo que sigue en las formas de onda) y se detiene. Si el programa se cuelga, se corta en 125 000 ciclos con `TIMEOUT`. Si llega otro texto, dice `ERROR` y muestra qué llegó.

Los archivos que genera (`sim.vvp` y el `.vcd`) quedan en `/tmp/tt_um_femto`, fuera del repositorio: un VCD puede pesar cientos de MB. Esa carpeta es la variable `OUT`, definida al principio del Makefile (`OUT ?= /tmp/$(TOP)`); se cambia con `make sim OUT=/tmp/otra` y se borra con `make clean`.

---

## 2.3 Qué hace `make sim`

El objetivo `sim` del [`Makefile`](../../design/vlsi/tinytapeout/Makefile) son dos comandos:

```make
sim:
	iverilog -o $(OUT)/sim.vvp -DBENCH -DSIM -DPASSTHROUGH_PLL -DBOARD_FREQ=27 -DCPU_FREQ=27 \
		$(TOP)_TB.v $(OBJS) $(SIM_OBJS)
	vvp $(OUT)/sim.vvp +vcd=$(OUT)/$(TOP)_TB.vcd
```

**Los archivos** se agrupan en tres variables:

| Variable | Archivos | Qué son |
|---|---|---|
| `$(TOP)_TB.v` | `tt_um_femto_TB.v` | El testbench |
| `OBJS` | `femto.v`, `femtorv32_quark_un_irq.v`, `MappedSPIBus.v`, `perip_uart.v`, `uart.v` | El RTL del procesador (DUT) |
| `SIM_OBJS` | `spiflash.v`, `spiram.v`, `tb_limite.v` | Los modelos del testbench |

**Las opciones `-D`** definen macros, como `#define` en C. El Verilog las usa con `` `ifdef `` para incluir o quitar partes del código:

| Opción | Efecto |
|---|---|
| `-DBENCH` | `femto.v` imprime en la terminal cada carácter que el programa escribe en la UART. Por eso el texto aparece aunque `tb_limite` no lo imprima. |
| `-DSIM` | El testbench guarda en el VCD todas las señales internas del procesador (en los netlists solo los pines). |
| `-DPASSTHROUGH_PLL`, `-DBOARD_FREQ=27`, `-DCPU_FREQ=27` | El reloj entra directo al procesador, sin el PLL que se usa en la FPGA. |

**El `+vcd=...`** de `vvp` es un *plusarg*: un argumento que el testbench lee con `$value$plusargs` para saber dónde guardar el VCD. La flash usa otro, `+firmware=archivo.hex`, para cargar un programa distinto sin tocar el testbench.

---

## 2.4 El testbench por partes

[`tt_um_femto_TB.v`](../../design/vlsi/tinytapeout/tt_um_femto_TB.v) tiene seis bloques. Vale la pena abrirlo junto a esta sección.

**1. Señales.** Un `reg` para lo que el testbench maneja (reloj, reset, la entrada RXD de la UART) y un `wire` para lo que maneja otro módulo (TXD, las líneas SPI).

**2. El procesador.** Se instancia con la interfaz de Tiny Tapeout, la misma del chip: 8 entradas (`ui_in`) y 8 salidas (`uo_out`).

```verilog
tt_um_femto uut(
    .clk    (CLK),
    .rst_n  (RESET),
    .ui_in  ({4'b0000, interrupt_request, RXD, 1'b0, spi_miso}),
    .uo_out ({TXD, LEDS, spi_clk, libre4, spi_cs_n_ram, spi_cs, libre1, spi_mosi}));
```

Las llaves `{ }` concatenan: `uo_out[7]` es TXD, `uo_out[0]` es MOSI.

**3. Las memorias.** La flash y la RAM comparten SCK, MOSI y MISO (bus SPI único); cada una tiene su propio chip select (`spi_cs` y `spi_cs_n_ram`). Como el modelo de la RAM no deja su salida en alta impedancia, el testbench escoge con un multiplexor de qué memoria viene MISO:

```verilog
assign spi_miso = (spi_cs_n_ram == 1'b0) ? spi_miso_ram : spi_miso_flash;
```

**4. Reloj y reset.** El reloj cambia cada 20 ns (periodo de 40 ns, 25 MHz). El reset es activo en bajo: empieza en 0 y a los 240 ns pasa a 1, y el procesador empieza a leer el programa desde la dirección 0 de la flash.

```verilog
initial         CLK <= 0;
always #(tck/2) CLK <= ~CLK;

initial begin
  RESET = 0;
  #240 RESET = 1;
end
```

**5. UART y fin de la simulación.** `tb_limite` recibe TXD. Cada bit de la UART dura 208 ciclos de reloj (con 24 MHz, 24 000 000 / 208 = 115 200 baudios). Se le dice cuántos caracteres esperar y cuál es el texto:

```verilog
localparam [8*64-1:0] TEXTO_ESPERADO = "Hello World";
tb_limite #(.MAX_CICLOS(125000), .MARGEN(50000), .CICLOS_POR_BIT(208),
            .MOSTRAR(MOSTRAR_UART), .BYTES_OBJETIVO(11), .TEXTO(TEXTO_ESPERADO))
  limite (.clk(CLK), .txd(TXD), .fin_estimulos(1'b0));
```

**6. Formas de onda.** `$dumpfile` abre el VCD y `$dumpvars` escoge qué señales se guardan: los pines, todo el procesador (con `-DSIM`), las memorias, los 32 registros del procesador y los primeros 64 bytes de la RAM. Más señales hacen el VCD más pesado; por eso en los netlists solo se guardan los pines.

> **El mismo testbench sirve tres veces.** `make sim` (RTL), `make sim_post` (netlist de Yosys, [capítulo 6](06_sintesis.md)) y `make tt_um_femto` (netlist del chip fabricado, [capítulo 8](08_gds.md)) usan este archivo. Si el netlist hace lo mismo que el RTL, la síntesis no cambió el comportamiento.

---

## 2.5 El programa que ejecuta el procesador

El programa está en ensamblador RISC-V: [`firmware/asm/test_ram_load.S`](../../design/vlsi/tinytapeout/firmware/asm/test_ram_load.S). Prueba las tres cosas que el procesador usa en el chip: leer instrucciones de la flash, escribir y leer la RAM, y enviar por la UART.

**Mapa de memoria.** El procesador habla con todo mediante direcciones; `femto.v` decide a quién va cada una según los 16 bits altos:

| Dirección | Qué hay |
|---|---|
| `0x0000_0000` | Flash SPI: el programa |
| `0x0001_0000` | RAM SPI (32 KiB) |
| `0x0040_0008` | UART, dato a enviar |
| `0x0040_0010` | UART, control y estado: bit 3 = enviar (`tx_wr`), bit 9 = ocupada (`tx_busy`) |

**Paso 1: guardar la frase en la RAM.** `li` carga una constante de 32 bits en un registro y `sw` la guarda en memoria. La frase va en tres palabras de 4 bytes:

```asm
lui   t0, 0x10              # t0 = 0x00010000 (inicio de la RAM)
li    t3, 0x6C6C6548        # "Hell"
sw    t3, 0(t0)
li    t3, 0x6F57206F        # "o Wo"
sw    t3, 4(t0)
li    t3, 0x00646C72        # "rld" y el 0 que marca el final
sw    t3, 8(t0)
```

Las letras parecen al revés porque el RISC-V es **little-endian**: el byte menos significativo de la palabra va en la dirección más baja. `0x6C6C6548` guarda `48` (`H`) en la dirección 0, `65` (`e`) en la 1, `6C` (`l`) en la 2 y `6C` (`l`) en la 3:

| Dirección en la RAM | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Byte | `48` | `65` | `6C` | `6C` | `6F` | `20` | `57` | `6F` | `72` | `6C` | `64` | `00` |
| Carácter | H | e | l | l | o | espacio | W | o | r | l | d | fin |

**Paso 2: leer la RAM y enviar cada letra.** El programa lee una palabra con `lw` y saca sus 4 bytes uno por uno, del menos significativo al más significativo (`andi` con `0xFF` y luego `srli` de 8 bits). Si el byte es 0, vuelve a empezar la frase. Si no, espera a que la UART esté libre y lo envía:

```asm
wait_tx:
    lw    t5, 0(t2)             # lee el estado de la UART
    andi  t5, t5, 0x200         # bit 9: tx_busy
    bnez  t5, wait_tx           # si está ocupada, espera
    sw    t4, 0(t1)             # escribe la letra en el registro de datos
    li    t6, 0x08
    sw    t6, 0(t2)             # tx_wr = 1: empieza a enviar
    li    t6, 0x00
    sw    t6, 0(t2)             # tx_wr = 0
```

**Del `.S` al `.hex`.** El ensamblador convierte el programa en números (código de máquina) y `objcopy` los escribe en `firmware_flash.hex`, que es lo que carga el modelo de la flash. Cada línea del `.hex` son bytes en hexadecimal: `13 00 00 00` es la primera instrucción (`nop`).

---

## 2.6 Ejercicio: cambiar el mensaje

Cambiar `Hello World` por `Hola Femto!`, que también tiene 11 caracteres.

**1. Calcular las tres palabras.** Se buscan los códigos ASCII de cada letra (`man ascii` en la terminal) y se escriben de 4 en 4, al revés:

| Letras | Bytes (en orden) | Palabra para `li` |
|---|---|---|
| `Hola` | `48 6F 6C 61` | `0x616C6F48` |
| ` Fem` | `20 46 65 6D` | `0x6D654620` |
| `to!` + fin | `74 6F 21 00` | `0x00216F74` |

**2. Cambiar el programa.** En `design/vlsi/tinytapeout/firmware/asm/test_ram_load.S`, las tres líneas `li t3, ...` del paso 1:

```asm
li    t3, 0x616C6F48        # "Hola"
li    t3, 0x6D654620        # " Fem"
li    t3, 0x00216F74        # "to!" y el 0 final
```

Con `nano test_ram_load.S` se edita en la misma terminal: **Ctrl + O** y Enter guarda, **Ctrl + X** sale. Los comentarios (`# "Hell"`) no cambian el programa; se pueden actualizar o dejar así.

![Las tres palabras cambiadas en nano](img/cap02/02_nano.png)

**3. Compilar.** Genera el `.hex` nuevo y lo copia a `tinytapeout/` (compilador del [capítulo 1, sección 1.6](01_instalacion.md#16-compilador-risc-v)):

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout/firmware/asm
make CROSS=riscv-none-elf
```

**4. Simular sin cambiar el testbench.** El testbench todavía espera `Hello World`:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make sim
```

```text
[tb_limite] ERROR: se esperaba "Hello World" y llegó "Hola Femto!" (97003 ciclos)
```

![El testbench detecta que el texto cambió](img/cap02/03_error.png)

Eso es lo que hace un buen testbench: comprueba el resultado solo, sin que haya que mirarlo.

**5. Actualizar lo esperado.** En `tt_um_femto_TB.v`, cambiar `"Hello World"` por `"Hola Femto!"` en la línea de `TEXTO_ESPERADO` y simular otra vez. `Hello World` también aparece en un comentario más arriba; para ir directo a la línea correcta, en `nano` se busca con **Ctrl + W** el texto `= "Hello`:

```verilog
  localparam [8*64-1:0] TEXTO_ESPERADO = "Hola Femto!";
```


```text
[tb_limite] OK: llegó "Hola Femto!" (22 caracteres en total), terminó en 97003 ciclos
```

![Ejercicio terminado](img/cap02/04_ejercicio.png)

Si el mensaje nuevo tiene otro largo, se cambia también `BYTES_OBJETIVO` (la cantidad de caracteres) y se agregan o quitan palabras en el programa: la última siempre debe llevar un byte `00` para marcar el final.

**6. Volver al original.** El `.hex`, el `.S` y el testbench están en el repositorio, así que se recuperan con:

```bash
cd ~/riscv-vlsi
git checkout -- design/vlsi/tinytapeout
git status --short        # no debe mostrar nada
```

---

## 2.7 Otras simulaciones

| Carpeta | Comando | Qué simula | Capítulo |
|---|---|---|---|
| `design/vlsi/tinytapeout/` | `make sim` | El procesador (RTL) con flash, RAM y UART | este |
| `design/vlsi/tinytapeout/` | `make cocotb` | 10 pruebas automáticas en Python | [4](04_cocotb.md) |
| `design/vlsi/tinytapeout/cores/*/` | `make sim`, `make sim_per`... | Cada periférico por separado (multiplicador, divisor, RAM de doble puerto...) | [5](05_perifericos.md) |
| `design/vlsi/tinytapeout/` | `make sim_post` | El netlist que genera Yosys, con el mismo testbench | [6](06_sintesis.md) |
| `design/vlsi/tinytapeout/` | `make tt_um_femto` | El netlist post-layout del chip fabricado (unos 9 min) | [8](08_gds.md) |
| `design/femto_UN_fabricated/verification/` | `make all` | 98 pruebas del diseño fabricado | [4](04_cocotb.md) |

Los resultados esperados de todas están en [`design/RESULTADOS_SIMULACION.md`](../../design/RESULTADOS_SIMULACION.md).

---

## 2.8 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `[tb_limite] ERROR: se esperaba ... y llegó ...` | El programa envió otro texto. Si se cambió el programa, actualizar `TEXTO_ESPERADO` (y `BYTES_OBJETIVO` si cambió el largo). Si no se cambió nada, volver al original con `git checkout -- design/vlsi/tinytapeout`. |
| `[tb_limite] TIMEOUT: se cortó en MAX_CICLOS` | El programa no envió los caracteres esperados a tiempo: se colgó o envía menos. Revisar el programa y ver en GTKWave dónde se quedó el `PC` ([capítulo 3](03_gtkwave.md)). |
| `[tb_limite] AVISO: la UART no envió nada` | El procesador no llegó a la UART: revisar que `firmware_flash.hex` exista y no esté vacío. |
| `syntax error` al compilar con `iverilog` | Error en un `.v`: el mensaje dice el archivo y la línea. |
| `VVP input file 12.0 can not be run with run time version 13.0` | Quedó un `sim.vvp` de otra versión de Icarus: `make clean` y volver a simular. |
| `riscv32-unknown-elf-as: command not found` al compilar el programa | Falta el prefijo del compilador: `make CROSS=riscv-none-elf`. |
