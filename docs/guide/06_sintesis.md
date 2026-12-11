# 6. Síntesis y simulación post-síntesis

La **síntesis** convierte el Verilog (una descripción de *qué hace* el circuito) en un **netlist**: una lista de compuertas y flip-flops conectados. Lo hace **Yosys**. Con una librería de celdas de una tecnología real, SkyWater 130 nm (la del chip fabricado), el netlist dice exactamente qué celdas lleva el chip y cuánta área ocupan. Después, ese netlist se simula con el mismo testbench del RTL para comprobar que se comporta igual.

**Antes de empezar:** OSS CAD Suite (trae Yosys) y los capítulos 2 y 4. No hace falta el entorno de Tiny Tapeout: la librería de celdas se descarga sola (13 MB) la primera vez.

## Contenido

1. [De Verilog a compuertas](#61-de-verilog-a-compuertas)
2. [Primer ejemplo: sintetizar el contador](#62-primer-ejemplo-sintetizar-el-contador)
3. [Con las celdas de SkyWater 130 nm](#63-con-las-celdas-de-skywater-130-nm)
4. [Sintetizar el femto_UN](#64-sintetizar-el-femto_un)
5. [Qué hace cada paso del script](#65-qué-hace-cada-paso-del-script)
6. [Simulación post-síntesis](#66-simulación-post-síntesis)
7. [Ejercicio: un contador más grande](#67-ejercicio-un-contador-más-grande)
8. [Problemas frecuentes](#68-problemas-frecuentes)

---

## 6.1 De Verilog a compuertas

```text
RTL (.v)  ──►  Yosys  ──►  netlist genérico ($_AND_, $_XOR_, $_DFF_...)
                  │
                  └── con la librería de celdas (.lib) ──►  netlist de celdas reales
                                                             (sky130_fd_sc_hd__nand2_1, __dfxtp_1...)
                                                             + número de celdas y área
```

La **librería de celdas** (`sky130_fd_sc_hd__tt_025C_1v80.lib`) describe cada compuerta que el fabricante sabe hacer: qué función lógica cumple, cuánta área ocupa y cuánto tarda. `hd` es la familia de *alta densidad*; `tt_025C_1v80` es la esquina típica: proceso típico, 25 °C y 1,8 V. Es la que usa el chip fabricado con Tiny Tapeout.

---

## 6.2 Primer ejemplo: sintetizar el contador

El contador de 8 bits del capítulo 4, en [`design/ejemplos/sintesis_contador/`](../../design/ejemplos/sintesis_contador/):

```bash
cd ~/riscv-vlsi/design/ejemplos/sintesis_contador
make
```

```text
       22 cells
        5   $_AND_
        1   $_NAND_
        1   $_NOT_
        8   $_SDFFE_PP0P_
        1   $_XNOR_
        6   $_XOR_
```

![Síntesis genérica del contador](img/cap06/01_generica.png)

Son las celdas genéricas de Yosys: 8 flip-flops (uno por bit de la cuenta) y 14 compuertas que calculan `count + 1`. El nombre `$_SDFFE_PP0P_` describe el flip-flop: `DFF` con reset **S**íncrono y habilitación (**E**nable); `PP0P` quiere decir reloj por flanco de subida, reset activo en 1, reset a 0 y enable activo en 1. Es justo lo que pide el `always` de `contador.v`.

El netlist queda en la carpeta de salidas (la ruta la muestra `make`). Se puede leer como Verilog; un fragmento (los nombres internos `_00_`, `_09_` cambian con la versión de Yosys):

```verilog
assign _09_[1] = count[1] ^ count[0];         // el bit 1 cambia cuando el bit 0 es 1
assign _00_ = ~(count[1] & count[0]);
...
always @(posedge clk)
  if (rst) count[0] <= 1'h0;
  else if (en) count[0] <= _08_[0];
```

Es el sumador de `count + 1` escrito bit a bit con compuertas: cada bit cambia cuando todos los bits de abajo están en 1.

---

## 6.3 Con las celdas de SkyWater 130 nm

```bash
make sky130
```

La primera vez descarga la librería de celdas en `~/.cache/riscv-vlsi/` (13 MB). Si está instalado el entorno de Tiny Tapeout ([sección 1.8](01_instalacion.md#18-entorno-de-tiny-tapeout-gds)), usa la del PDK y no descarga nada.

```text
       28  284.022 cells
        6   30.029   sky130_fd_sc_hd__a21oi_1
        1    8.758   sky130_fd_sc_hd__a311oi_1
        2   12.512   sky130_fd_sc_hd__a31oi_1
        2   12.512   sky130_fd_sc_hd__and3_1
        2   17.517   sky130_fd_sc_hd__and4_1
        8  160.154   sky130_fd_sc_hd__dfxtp_1
        4   20.019   sky130_fd_sc_hd__nor3_1
        2   15.014   sky130_fd_sc_hd__o21a_1
        1    7.507   sky130_fd_sc_hd__o21bai_1

   Chip area for module '\contador': 284.022400
     of which used for sequential elements: 160.153600 (56.39%)
```

Cada línea es: cantidad de celdas, área que ocupan (µm²) y tipo de celda. La primera fila es el total: 28 celdas y 284 µm².

![Síntesis del contador con las celdas de SkyWater](img/cap06/02_sky130.png)

Ahora cada celda es una compuerta real del chip. Los nombres dicen qué son:

| Celda | Qué es |
|---|---|
| `dfxtp_1` | Flip-flop D por flanco de subida, sin set ni reset propios: el reset síncrono del contador lo hacen las compuertas que van antes de su entrada D |
| `nand2_1`, `nor3_1`, `and3_1`, `xor2_1`, `xnor2_1` | NAND de 2 entradas, NOR de 3, AND de 3, XOR y XNOR de 2 |
| `a21oi_1` | *AND-OR-Invert*: `!((A1 & A2) | B1)` en una sola celda |
| `o21ai_0` | *OR-AND-Invert*: `!((A1 | A2) & B1)` |
| `mux2_1` | Multiplexor de 2 entradas |
| `clkinv_1` | Inversor |

El número del final (`_1`, `_0`, `_2`...) es la **fuerza** de la celda: cuánta corriente puede entregar (más fuerza, más área). El contador ocupa unos 284 µm², un cuadrado de menos de 17 µm de lado, y más de la mitad es de los 8 flip-flops (*sequential elements*).

---

## 6.4 Sintetizar el femto_UN

El mismo proceso con el procesador completo:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make sintesis
```

```text
     7089  7.5E+04 cells
   Chip area for module '\tt_um_femto': 74975.657600
Netlist: /tmp/riscv-vlsi/vlsi/tinytapeout/tt_um_femto_sky.v   Reporte: /tmp/.../sintesis_area.txt
```

![Síntesis del femto_UN](img/cap06/03_sintesis_femto.png)

Unas 7 100 celdas y 75 000 µm² (0,075 mm²) con el Yosys del OSS CAD Suite. Las más usadas:

```bash
grep sky130_fd_sc_hd__ /tmp/riscv-vlsi/vlsi/tinytapeout/sintesis_area.txt | sort -n -r | head
```

En Ubuntu la carpeta puede ser `/dev/shm/riscv-vlsi/...`: la ruta exacta la muestra `make sintesis`.

```text
      993 2.98E+04   sky130_fd_sc_hd__edfxtp_1
      888 4.44E+03   sky130_fd_sc_hd__o21ai_0
      825  3096.72   sky130_fd_sc_hd__nor2_1
      746  2.8E+03   sky130_fd_sc_hd__nand2_1
      742 3.71E+03   sky130_fd_sc_hd__a21oi_1
      544 1.09E+04   sky130_fd_sc_hd__dfxtp_1
      225   844.56   sky130_fd_sc_hd__clkinv_1
      223 5.02E+03   sky130_fd_sc_hd__mux4_2
      ...
```

| Celda | Cantidad | Para qué |
|---|---|---|
| `edfxtp_1` | 993 | Flip-flops **con habilitación** (*enable*): casi todos son el **banco de registros**: 31 registros × 32 bits = 992 (`x0` siempre vale 0 y no se guarda). Ocupan 29 800 µm², el 40 % del procesador |
| `dfxtp_1` | 544 | Los demás flip-flops: PC, instrucción, estado, registros del bus SPI y de la UART |
| `o21ai_0`, `nor2_1`, `nand2_1`, `a21oi_1` | 740–890 cada una | Lógica combinacional: la ALU, la decodificación de instrucciones, el control |
| `mux4_2` | 223 | Multiplexores de 4 entradas: eligen qué registro se lee del banco |

El reporte también dice `of which used for sequential elements: 40709 (54.30%)`: más de la mitad del área son flip-flops.

> **La versión de Yosys cuenta.** Con Yosys 0.33 (el de `apt` en algunas distribuciones) la misma síntesis da unas 10 300 celdas y 78 000 µm²: esa versión no sabe usar la celda `edfxtp_1` y arma cada flip-flop con habilitación con un `dfxtp_1` y un multiplexor delante. Los flip-flops son los mismos (unos 1 540); cambia la lógica alrededor. Por eso los números de la guía son aproximados.

El banco de registros es la parte más grande del procesador: en el chip son flip-flops sueltos porque el diseño no usa macros de memoria (las versiones mejoradas del curso exploran OpenRAM para eso).

---

## 6.5 Qué hace cada paso del script

El objetivo `sintesis` del [`Makefile`](../../design/vlsi/tinytapeout/Makefile) le da a Yosys esta lista de comandos:

| Comando de Yosys | Qué hace |
|---|---|
| `read_verilog` | Lee el RTL del procesador |
| `hierarchy -check -top tt_um_femto` | Arma la jerarquía desde el módulo de arriba y revisa que no falte ningún módulo |
| `synth -top tt_um_femto -flatten` | La síntesis genérica: optimiza, convierte procesos en flip-flops y lógica, y aplana la jerarquía en un solo módulo |
| `dfflibmap -liberty <lib>` | Cambia los flip-flops genéricos por flip-flops de la librería |
| `abc -liberty <lib>` | Cambia la lógica genérica por compuertas de la librería, buscando pocas celdas y poco retardo (lo hace la herramienta ABC) |
| `setundef -zero` | Las señales sin valor definido pasan a 0 |
| `hilomap ... conb_1` | Los 0 y 1 constantes se sacan de una celda `conb_1` (en el chip no hay cables "a tierra" sueltos) |
| `splitnets`, `opt_clean -purge` | Separa los buses en bits y borra cables sin uso |
| `insbuf ... buf_2` | Agrega buffers donde una salida va directo a otra salida |
| `stat -liberty <lib>` | El reporte: celdas por tipo y área total (`sintesis_area.txt`) |
| `write_verilog` | Escribe el netlist (`tt_um_femto_sky.v`) |

El ejemplo del contador usa solo los esenciales: `read_verilog`, `synth`, `dfflibmap`, `abc`, `stat` y `write_verilog`.

---

## 6.6 Simulación post-síntesis

El netlist debe hacer exactamente lo mismo que el RTL. Para comprobarlo se simula con **el mismo testbench** del capítulo 2:

```bash
make sim_post
```

```text
[tb_limite] OK: llegó "Hello World" (22 caracteres en total), terminó en 97003 ciclos
```

![Simulación post-síntesis](img/cap06/04_sim_post.png)

Mismo texto y **mismos 97 003 ciclos** que `make sim`: la síntesis no cambió el comportamiento. Si hubiera un error (por ejemplo, un registro sin reset que en el RTL arranca en 0 por casualidad), aquí aparecería: la versión mejorada del procesador tenía uno así en `uart.v` y `MappedSPIBus.v`, y lo encontró precisamente esta simulación.

Lo que cambia respecto a `make sim`:

| | `make sim` (RTL) | `make sim_post` (netlist) |
|---|---|---|
| Qué se simula | El Verilog de `femto_UN/src` | `tt_um_femto_sky.v`: unas 10 000 celdas |
| Modelos | — | `verilog_model/sky130_fd_sc_hd.v`: el Verilog de cada celda |
| `-DFUNCTIONAL -DUNIT_DELAY=#1` | — | Usa el modelo lógico de cada celda (sin tiempos reales) con un retardo de 1 unidad |
| Tiempo | Segundos | Más lento: se simula cada compuerta |
| Ondas (`make ver_post`) | Todas las señales internas | Solo los pines del chip: los nombres internos ya no existen |

La simulación post-síntesis comprueba la **lógica**, no los tiempos: los retardos reales de las celdas y los cables se revisan después del layout (capítulo 8).

**Ver el circuito (opcional).** `make svg` dibuja los bloques del procesador y sus conexiones en `femto.svg`; necesita `netlistsvg` (sección 1.7).

---

## 6.7 Ejercicio: un contador más grande

El contador tiene un parámetro `ANCHO` (8 bits por defecto). Sintetizarlo con 16 bits:

```bash
cd ~/riscv-vlsi/design/ejemplos/sintesis_contador
make sky130 ANCHO=16
```

Comparar con el de 8 bits:

Completar la tabla con lo que dice el reporte:

| Ancho | Celdas | Flip-flops (`dfxtp_1`) | Área (µm²) |
|---|---|---|---|
| 8 bits | 28 | 8 | 284 |
| 16 bits | | | |
| 32 bits | | | |

¿El área crece en proporción al número de bits? Comparar cuánto crecen los flip-flops (uno por bit) y cuánto el resto de las celdas, que forman el sumador. (La fila de 8 bits es con Yosys 0.71; con otra versión los números cambian un poco.)

---

## 6.8 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `curl: (6) Could not resolve host` al sintetizar | No hay internet para descargar la librería. Conectarse y repetir; o indicar una que ya esté en el computador con `make sintesis LIB=<archivo .lib>`. |
| `ERROR: Module ... is not part of the design` | Falta un archivo en `read_verilog` o el nombre del módulo de arriba está mal escrito. |
| `make sim_post` termina con `TIMEOUT` o el texto sale con `x` | El netlist no se comporta como el RTL. Lo más común: un registro sin reset que en el netlist arranca en `x`. Revisar el reset de los registros del RTL. |
| Los números de celdas y área no son exactamente los de la guía | Dependen de la versión de Yosys y ABC (sección 6.4); deben estar cerca. |
| El reporte no muestra la tabla de celdas o tiene otro formato | Las versiones nuevas de Yosys escriben `cantidad  área  celda`; las viejas, `Number of cells:` y `celda  cantidad`. Los Makefiles muestran el reporte completo en los dos casos. |
| `make ver_post` no muestra las señales internas | Es lo esperado: en el netlist solo se guardan los pines del chip. |
