# 3. Formas de onda con GTKWave

La consola dice si el programa funcionó; **GTKWave** muestra *por qué*. Cada simulación guarda un archivo `.vcd` con el valor de cada señal en cada instante, y GTKWave lo dibuja como un analizador lógico: el reloj, los chip select de las memorias, los datos del bus SPI, la línea TXD de la UART, los registros del procesador.

**Antes de empezar:** la simulación del [capítulo 2](02_simulacion.md) corrida (`make sim` en `design/vlsi/tinytapeout`).

## Contenido

1. [Abrir las formas de onda](#31-abrir-las-formas-de-onda)
2. [Moverse por el tiempo](#32-moverse-por-el-tiempo)
3. [Cómo se ven los valores](#33-cómo-se-ven-los-valores)
4. [Recorrido 1: el arranque](#34-recorrido-1-el-arranque)
5. [Recorrido 2: la escritura en la RAM](#35-recorrido-2-la-escritura-en-la-ram)
6. [Recorrido 3: una letra por la UART](#36-recorrido-3-una-letra-por-la-uart)
7. [Agregar señales y guardar la vista](#37-agregar-señales-y-guardar-la-vista)
8. [Las demás vistas](#38-las-demás-vistas)
9. [Problemas frecuentes](#39-problemas-frecuentes)

---

## 3.1 Abrir las formas de onda

Después de `make sim`, en la misma carpeta:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make ver
```

GTKWave abre con las señales ya organizadas por grupos (reloj y reset, procesador, bus SPI, controlador `MappedSPIBus`, memorias, la frase guardada en la RAM, UART, interrupciones y registros). No hace falta buscarlas: las pone el archivo de vista `tt_um_femto_sim.gtkw`.

![Ventana de GTKWave](img/cap03/01_ventana.png)

| Zona | Qué es |
|---|---|
| Barra de menús y botones (arriba) | Archivo, edición, búsqueda, tiempo, marcadores y vista; los botones de zoom están en la barra |
| **SST** (arriba a la izquierda) | El árbol del diseño: `tt_um_femto_TB` y, adentro, `uut` (el procesador), `flash0`, `flashram0`... |
| **Signals** (abajo a la izquierda) | Las señales del módulo elegido en el árbol, con un buscador y los botones *Append*, *Insert* y *Replace* para agregarlas |
| Nombres (centro) | Las señales que se están viendo y, después del `=`, su valor en el marcador |
| Ondas (derecha) | Las formas de onda; la regla de arriba es el tiempo |
| *Marker* y *Cursor* (arriba a la derecha) | El tiempo del marcador (línea roja) y el de la posición del mouse |

> **En WSL, si no se ven los menús ni el árbol de señales**, la ventana quedó más grande que la pantalla. Arrastrar la esquina inferior de la ventana para cambiar su tamaño, o maximizarla, hasta que aparezcan.

---

## 3.2 Moverse por el tiempo

La simulación dura unos 3,9 ms, pero cada ciclo de reloj dura 40 ns: para ver algo hay que acercarse.

| Botón | Qué hace |
|---|---|
| ⊞ | **Zoom Fit**: toda la simulación en la pantalla |
| ＋ / − | Acercar / alejar (también `Ctrl` + rueda del mouse sobre las ondas) |
| ↶ | Deshacer el último zoom |
| \|‹ y ›\| | Ir al inicio o al final |
| ‹ y › | Mover el marcador al flanco anterior o siguiente de la señal seleccionada |
| ⟳ | Recargar el VCD después de volver a simular |

**El marcador.** Un clic sobre las ondas pone el marcador (línea roja) y los nombres muestran el valor de cada señal en ese instante. Con zoom suficiente se ven los ciclos de reloj uno por uno: cada `CLK` es un periodo de 40 ns y `spi_clk` cambia cada 2 ciclos de `CLK` (periodo de 160 ns):

![Zoom hasta ver los ciclos de reloj](img/cap03/02_zoom_ciclos.png)

**Abrir ya en un intervalo.** Como hacer zoom a mano hasta un punto exacto toma tiempo, `make ver` acepta el intervalo y el instante del marcador:

```bash
make ver DESDE=0 HASTA=12us MARCA=10520ns
```

Los tiempos llevan su unidad pegada al número (`ns`, `us`, `ms`). El script [`sim_common/vista.py`](../../design/vlsi/sim_common/vista.py) copia la vista con ese zoom y ese marcador, y GTKWave abre la copia. El zoom se calcula para una ventana de tamaño normal: en una pantalla más angosta se ve un poco menos del intervalo, y con **＋** / **−** se ajusta. Los recorridos de este capítulo se abren así.

Así abre `make ver DESDE=318us HASTA=400us MARCA=321620ns` en GTKWave 4.0 (Windows + WSL): la regla empieza en 318 µs y el marcador (*Marker* = 321 620 000 ps) queda donde empieza la primera letra por la UART:

![make ver con intervalo y marcador](img/cap03/06_ver_intervalo.png)

**Medir un tiempo.** Se selecciona la señal con un clic en su nombre, se pone el marcador cerca de un flanco y se usa **›** para que salte exactamente al flanco: *Marker* muestra el tiempo. Se anota, se salta al flanco siguiente y se restan los dos tiempos.

---

## 3.3 Cómo se ven los valores

| Cómo se ve | Qué significa |
|---|---|
| Línea abajo / arriba | Señal de 1 bit en 0 / en 1 |
| Caja con un número | Bus de varios bits; el número cambia en cada transición (las `X` entre cajas son los cambios) |
| `+` dentro de una caja | El valor no cabe en el ancho de la caja: hacer más zoom |
| Rojo, valor `x` | Desconocido: la señal no se ha inicializado (por ejemplo, un registro que el programa nunca escribió) |
| Línea a media altura, valor `z` | Alta impedancia: nadie maneja la señal (MISO cuando ninguna memoria está seleccionada) |

**Formatos.** Clic derecho sobre el nombre de una señal → **Data Format** → *Hex*, *Decimal*, *Signed Decimal*, *Binary* o *ASCII*. La vista ya trae cada señal en el formato útil: los buses en hexadecimal, los estados en decimal y los bytes de la RAM en **ASCII**, por eso se leen como letras (`H`, `e`, `l`...). En ASCII, un byte que no es una letra se ve como `.`.

---

## 3.4 Recorrido 1: el arranque

```bash
make ver DESDE=0 HASTA=12us MARCA=10520ns
```

![Arranque: primera lectura de la flash](img/cap03/03_arranque.png)

1. **240 ns:** `RESET` sube a 1. El procesador pide la instrucción de la dirección 0: `mem_address = 00000000`.
2. **280 ns:** `spi_cs` baja a 0. Empieza una lectura de la flash: `spi_clk` da 64 pulsos (comando `03`, dirección de 3 bytes y 4 bytes de dato) y `spi_addr` del modelo de la flash muestra cómo va llegando la dirección.
3. **10,52 µs** (el marcador): `spi_cs` vuelve a 1 y `mem_rdata = 00000013`. Ese número es la instrucción `nop` del programa: la primera línea de `test_ram_load.S`.
4. Justo después `PC` pasa a `000004` y comienza la lectura de la siguiente instrucción.

Cada instrucción tarda unos 10 µs en llegar por SPI (64 bits × 160 ns). Por eso el procesador del chip es lento: no tiene memoria interna para el programa y lo lee bit a bit de la flash.

---

## 3.5 Recorrido 2: la escritura en la RAM

```bash
make ver DESDE=93us HASTA=105us MARCA=104200ns
```

![Escritura de "Hell" en la RAM](img/cap03/04_escritura_ram.png)

Es la instrucción `sw t3, 0(t0)` del programa, que guarda `"Hell"` en la dirección `0x00010000`:

1. `mem_address = 00010000` y `mem_wdata = 6C6C6548`: el procesador pide escribir esa palabra. `cs` cambia a `1000000`: la dirección es de la RAM.
2. `spi_cs_n_ram` baja dos veces. La primera, corta, envía el comando `06` (*Write Enable*, ver `instruction` en el modelo de la RAM). La segunda envía el comando `02` (*Write*), la dirección y los 4 bytes.
3. En el modelo de la RAM, `dataReg` toma `48`, `65`, `6C`, `6C` uno tras otro y `Saddr` avanza de 0 a 3: los bytes llegan en orden little-endian.
4. En el grupo *RAM: frase guardada*, `mem[0]` a `mem[3]` pasan de `.` a `H`, `e`, `l`, `l`.
5. A los 104,2 µs (el marcador) termina la trama y el procesador sigue con la siguiente instrucción.

---

## 3.6 Recorrido 3: una letra por la UART

```bash
make ver DESDE=318us HASTA=400us MARCA=321620ns
```

![La letra H en la línea TXD](img/cap03/05_uart.png)

La línea `TXD` está en 1 cuando no se envía nada. Cada carácter va así: un **bit de inicio** (0), los **8 bits del dato empezando por el menos significativo** y un **bit de parada** (1). La primera letra es `H` = `0x48` = `0100 1000`:

| Bit | Inicio | d0 | d1 | d2 | d3 | d4 | d5 | d6 | d7 | Parada |
|---|---|---|---|---|---|---|---|---|---|---|
| Valor en TXD | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 1 |

En las ondas: `TXD` baja a los 321,62 µs (marcador) y queda en 0 durante cuatro bits (inicio, d0, d1 y d2). Sube para d3, baja para d4 y d5, sube para d6, baja para d7 y sube con el bit de parada.

**Ejercicio: medir un bit.** Seleccionar `TXD`, poner el marcador en el flanco de bajada de 321,62 µs y saltar con **›** al siguiente flanco (354,90 µs). Son 33,28 µs para 4 bits: **8,32 µs por bit** = 208 ciclos de 40 ns, lo que dice el testbench. En el chip, con un reloj de 24 MHz, esos 208 ciclos dan 115 200 baudios.

---

## 3.7 Agregar señales y guardar la vista

La vista no trae todos los registros del procesador. Para agregar `t3` (registro `x28`), donde el programa arma cada palabra antes de guardarla:

1. En **SST**, abrir `tt_um_femto_TB` → `uut` → `femto0` → `CPU`.
2. En **Signals**, escribir `registerFile` en el buscador de abajo.
3. Seleccionar `registerFile[28][31:0]` y presionar **Append**: aparece al final de la lista de nombres.
4. Clic derecho sobre su nombre → **Data Format** → **Hex**.
5. Con `make ver DESDE=70us HASTA=105us` se ve cómo se arma el valor: a los 73 µs `t3` pasa a `6C6C6000` y a los 83 µs a `6C6C6548`. El ensamblador convirtió `li t3, 0x6C6C6548` en dos instrucciones: `lui` carga los 20 bits altos y `addi` suma los 12 bajos. Después viene la escritura del recorrido 2.

**Guardar la vista.** *File* → *Write Save File As* y un nombre nuevo, por ejemplo `mi_vista.gtkw`. Para abrirla después:

```bash
gtkwave /tmp/riscv-vlsi/vlsi/tinytapeout/tt_um_femto_TB.vcd mi_vista.gtkw
```

(En Ubuntu el VCD puede estar en `/dev/shm/riscv-vlsi/...`; la ruta exacta la muestra `make sim` al final.)

> Si se quiere cambiar la vista del repositorio (`tt_um_femto_sim.gtkw`), al guardarla hay que borrar las líneas `[dumpfile]` y `[savefile]` que GTKWave agrega: tienen la ruta de cada computador y `make ver` ya pasa el VCD.

---

## 3.8 Las demás vistas

| Comando | Abre las ondas de | Vista |
|---|---|---|
| `make ver` | `make sim` (RTL) | `tt_um_femto_sim.gtkw` |
| `make ver_cocotb` | `make cocotb` ([capítulo 4](04_cocotb.md)) | `tt_um_femto_cocotb.gtkw` |
| `make ver_post` | `make sim_post` ([capítulo 6](06_sintesis.md)) | `tt_um_femto_post.gtkw` |
| `make ver_gl` | `make tt_um_femto` ([capítulo 8](08_gds.md)) | `tt_um_femto_gl.gtkw` |

Todos aceptan `DESDE`, `HASTA` y `MARCA`. Los periféricos del [capítulo 5](05_perifericos.md) tienen también su `make ver...` con su vista. En los netlists (`ver_post`, `ver_gl`) solo se ven los pines del chip: adentro hay miles de compuertas y sus nombres ya no son los del RTL.

---

## 3.9 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| No se ven los menús ni el panel *SST* (WSL) | La ventana es más grande que el área visible: arrastrar la esquina inferior o maximizarla. |
| `Could not initialize GTK!` o la ventana no abre (WSL) | WSLg no está activo: en PowerShell, `wsl --update` y `wsl --shutdown`, y abrir Ubuntu otra vez. |
| GTKWave dice que no encuentra el `.vcd` | El VCD está en RAM y se borra al apagar el computador o con `make clean`: correr `make sim` antes de `make ver`. |
| Las ondas no cambian después de volver a simular | GTKWave sigue mostrando el VCD anterior: botón ⟳ (recargar). |
| Todos los valores salen con `+` | Falta zoom: los valores no caben en las cajas. |
| `WARNING: Glycin running without sandbox` en la terminal | Aviso de una biblioteca de imágenes de GTKWave 4; no afecta nada. |
| `vista.py: tiempo no válido` o `HASTA debe ser mayor que DESDE` | El tiempo lleva la unidad pegada (`12us`, no `12 us`) y `HASTA` debe ser mayor que `DESDE`. |
