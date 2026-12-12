# 8. Layout del chip (GDS) con Tiny Tapeout

El **GDS** es el archivo con el layout del chip: las capas de metal, polisilicio y difusión que la fábrica usa para hacer las máscaras. Para llegar a él, **LibreLane** toma el Verilog y hace, en orden:

```
Verilog ──► síntesis ──► ubicación de celdas ──► árbol de reloj ──► ruteo ──► DRC / LVS ──► GDS
            (Yosys)       (OpenROAD)              (OpenROAD)        (OpenROAD)  (Magic, KLayout, Netgen)
```

Todo sobre el PDK **sky130A** de SkyWater 130 nm, el proceso en el que se fabricó el femto_UN con Tiny Tapeout (shuttle TTSKY25b).

**Antes de empezar:** Docker y el entorno de Tiny Tapeout instalados ([sección 1.8](01_instalacion.md#18-entorno-de-tiny-tapeout-gds)).

## 8.1 GDS del chip fabricado

Esta sección se probó completa en Windows 11 + WSL (Ubuntu 26.04).

**1. Preparar el entorno** ([sección 1.8](01_instalacion.md#18-entorno-de-tiny-tapeout-gds)). Si el script instala Docker, se detiene; después de `wsl --shutdown` y de comprobar Docker, se corre otra vez:

```bash
cd ~/riscv-vlsi/design/vlsi/Docs
./create_SDK_TinyTapeOut.sh docker setup
```

![Docker funcionando sin sudo](img/cap08/01_docker_hello.png)

![Entorno de Tiny Tapeout listo](img/cap08/02_setup.png)

**2. Generar el GDS:**

```bash
time ./create_SDK_TinyTapeOut.sh docker run 2>&1 | tee ~/tt_run.log
```

La primera vez descarga el PDK de SkyWater (con `ciel`) y la imagen de Docker de LibreLane, y luego corre el flujo completo. En WSL tardó **47 minutos** en total; las siguientes corridas no descargan nada. Termina con `==> Hardening complete`:

![Fin de la corrida](img/cap08/03_run.png)

Las etapas que se ven pasar en `tt_run.log`:

| Etapa | Herramienta | Qué hace |
|---|---|---|
| Lint | Verilator | Revisa el Verilog |
| Síntesis | Yosys | Como en el capítulo 6, con las celdas `sky130_fd_sc_hd` |
| STA | OpenROAD | Revisa los tiempos en tres esquinas: típica (25 °C, 1,80 V), lenta (100 °C, 1,60 V) y rápida (−40 °C, 1,95 V) |
| Floorplan y ubicación | OpenROAD | Define el área (4 × 2 tiles de Tiny Tapeout, unos 670 × 220 µm) y ubica cada celda en sus filas (`NesterovSolve` es la ubicación global) |
| Árbol de reloj (CTS) | OpenROAD | Agrega buffers para que el reloj llegue al mismo tiempo a los ~1 500 flip-flops |
| Ruteo | OpenROAD | Traza los cables en las capas de metal; es la etapa más larga |
| DRC | Magic, KLayout | Revisa las reglas de fabricación (anchos, separaciones, densidades) |
| LVS | Netgen | Compara el circuito extraído del layout con el netlist: deben ser el mismo |

**3. Revisar el resultado.** Las métricas quedan en `runs/wokwi/final/metrics.csv`:

```bash
R=~/ttsky25b-sdk/docker/femto_UN/runs/wokwi
ls -la $R/final/gds/
grep -E "^(design__instance__utilization|design__instance__area__stdcell|route__drc_errors|magic__drc_error__count|design__lvs_error__count|antenna__violating__nets|timing__setup__ws__corner:nom_tt_025C_1v80|timing__hold__ws__corner:nom_tt_025C_1v80|power__total)," $R/final/metrics.csv
```

Comparadas con las de la corrida oficial con la que se fabricó el chip ([`asic/femto_UN_ttsky25b/`](../../asic/femto_UN_ttsky25b/)):

| Métrica | Corrida en WSL | Corrida oficial (TTSKY25b) |
|---|---|---|
| Utilización del área | 76,04 % | 76,0 % |
| Área de celdas estándar | 113 440 µm² | 113 440 µm² |
| Holgura de setup, esquina típica | +3,50 ns | +3,50 ns |
| Holgura de hold, esquina típica | +0,31 ns | +0,31 ns |
| Potencia, esquina típica | 6,58 mW | 6,58 mW |
| Errores de DRC (ruteo / Magic) | 0 / 0 | 0 / 0 |
| Errores de LVS | 0 | 0 |
| Redes con violación de antena (no bloqueantes) | 20 | 20 |

**Son idénticas:** con el script, cualquier computador vuelve a generar el mismo layout que se mandó a fabricar. Eso es lo que permite estudiar el chip real y, sobre todo, partir de él para las versiones mejoradas.

**Holgura** (*slack*) es el margen de tiempo: positiva quiere decir que las señales llegan antes de lo necesario. **Antena** es una regla de fabricación: un cable largo conectado solo a la compuerta de un transistor puede acumular carga durante el proceso y dañarlo; LibreLane agrega diodos para evitarlo, y las 20 redes restantes no impidieron el envío.

| Resultado | Ruta |
|---|---|
| GDS final (27 MB) | `~/ttsky25b-sdk/docker/femto_UN/runs/wokwi/final/gds/tt_um_femto.gds` |
| Netlist post-layout (con alimentación) | `~/ttsky25b-sdk/docker/femto_UN/runs/wokwi/final/pnl/tt_um_femto.pnl.v` |
| Métricas | `~/ttsky25b-sdk/docker/femto_UN/runs/wokwi/final/metrics.csv` |
| Carpeta completa de la corrida | `~/ttsky25b-sdk/docker/femto_UN/runs/wokwi/` |
| Archivos de envío a Tiny Tapeout | `~/ttsky25b-sdk/docker/femto_UN/tt_submission/` |

**4. Ver el layout.** Las herramientas de Tiny Tapeout dibujan el GDS en una imagen:

```bash
cd ~/ttsky25b-sdk/docker/femto_UN
source ../venv/bin/activate
export PDK_ROOT=~/ttsky25b-sdk/docker/pdk PDK=sky130A
./tt/tt_tool.py --create-png
```

![Generación de la imagen del layout](img/cap08/04_create_png.png)

Para abrirla en Windows se copia a la carpeta Descargas. La ruta del usuario de Windows se obtiene con `wslpath` (no con `/mnt/c/Users/*/`, que también encuentra las carpetas *Default* y *Public*):

```bash
WINHOME=$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")
cp gds_render.png "$WINHOME/Downloads/"
```

![Layout del femto_UN: 4 × 2 tiles de Tiny Tapeout](img/cap08/05_gds_render.jpg)

Cada franja horizontal es una fila de celdas estándar; los colores son las capas (difusión, polisilicio, metales). A la derecha se ven filas con menos lógica, ocupadas por celdas de relleno. Las vistas 3D, el corte lateral y el detalle de las capas del diseño fabricado están en [`asic/femto_UN_ttsky25b/`](../../asic/femto_UN_ttsky25b/).

Otras opciones del script:

| Comando | Qué hace |
|---|---|
| `./create_SDK_TinyTapeOut.sh docker info` | Muestra versiones y rutas sin instalar nada |
| `./create_SDK_TinyTapeOut.sh docker all` | Prepara el entorno y genera el GDS en un solo paso |
| `./create_SDK_TinyTapeOut.sh native all` | Lo mismo sin Docker, con un entorno Nix |
| `TT_SDK_ROOT=/otra/ruta ./create_SDK_TinyTapeOut.sh docker all` | Instala el entorno en otra carpeta |
| `TT_PYTHON=/ruta/python3.12 ./create_SDK_TinyTapeOut.sh docker setup` | Usa ese Python para el entorno en lugar del que escoge el script |

## 8.2 GDS de otro proyecto de Tiny Tapeout

Para una versión mejorada del procesador o un proyecto nuevo se sigue la [guía oficial de Tiny Tapeout](https://tinytapeout.com/guides/local-hardening). El proyecto debe tener la estructura de Tiny Tapeout (`info.yaml`, `src/`, `test/`). Con `~/mi_proyecto` como ejemplo:

```bash
# 1. Herramientas de Tiny Tapeout dentro del proyecto
cd ~/mi_proyecto
git clone https://github.com/TinyTapeout/tt-support-tools tt

# 2. Entorno de Python
mkdir -p ~/ttsetup
python3 -m venv ~/ttsetup/venv
source ~/ttsetup/venv/bin/activate
pip install -r ~/mi_proyecto/tt/requirements.txt

# 3. PDK y versión de LibreLane
export PDK_ROOT=~/ttsetup/pdk
export PDK=sky130A
export LIBRELANE_TAG=3.0.17
pip install librelane==$LIBRELANE_TAG

# 4. Configuración y GDS
./tt/tt_tool.py --pdk $PDK --create-user-config
./tt/tt_tool.py --pdk $PDK --harden
```

La versión de LibreLane depende del shuttle: para TTSKY25b es `2.4.2`; para otros se busca `librelane-version` en el `action.yml` de [`tt-gds-action`](https://github.com/TinyTapeout/tt-gds-action) en la etiqueta del shuttle. En cada terminal nueva se repiten las tres líneas `export` y `source ~/ttsetup/venv/bin/activate`.

Comandos útiles después del `--harden`:

| Comando | Qué hace |
|---|---|
| `./tt/tt_tool.py --pdk $PDK --print-warnings` | Muestra los avisos de síntesis y de reloj |
| `./tt/tt_tool.py --pdk $PDK --create-png` | Genera `gds_render.png`, una imagen del layout |
| `./tt/tt_tool.py --pdk $PDK --open-in-klayout` | Abre el layout en KLayout |
| `./tt/tt_tool.py --pdk $PDK --open-in-openroad` | Abre el layout en la interfaz de OpenROAD |

Si la interfaz gráfica no abre (`cannot connect to display :0`), ejecutar `xhost +local:docker`.

## 8.3 Simulación del netlist post-layout

El netlist post-layout es el circuito final, celda por celda, tal como quedó en el GDS. Simularlo comprueba que el layout se comporta igual que el RTL.

**Netlist del chip fabricado.** El repositorio trae ese netlist (`design/vlsi/tinytapeout/tt_um_femto.v`) y su testbench:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make tt_um_femto
```

El objetivo compila el netlist con los modelos de las celdas de sky130 (`USE_POWER_PINS`, `FUNCTIONAL`, `UNIT_DELAY`) y tarda unos 9 minutos. Termina sola en unos 95 000 ciclos; las formas de onda se abren con `make ver_gl`. La UART repite caracteres: es el defecto conocido de la UART del chip fabricado, que la versión mejorada corrige (ver [`design/RESULTADOS_SIMULACION.md`](../../design/RESULTADOS_SIMULACION.md)).

**Netlist de otro proyecto.** Desde la carpeta `test` del proyecto, después del `--harden`:

```bash
cd ~/mi_proyecto/test
pip install -r requirements.txt
TOP_MODULE=$(cd .. && ./tt/tt_tool.py --pdk $PDK --print-top-module)
cp ../runs/wokwi/final/pnl/$TOP_MODULE.pnl.v gate_level_netlist.v
make -B GATES=yes
```

Si aparece `No rule to make target ... primitives.v`, ejecutar `ciel ls` para ver los PDK instalados y `ciel enable <hash>` con el más reciente.

## 8.4 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `ERROR: Docker was installed ... Log out and back in, then rerun this script` | Es lo esperado la primera vez: en PowerShell `wsl --shutdown`, abrir Ubuntu, comprobar `docker run --rm hello-world` y repetir el `setup`. |
| `Failed building wheel for gdstk` / `klayout` | El entorno se creó con Python 3.13 o más nuevo. El script actual usa Python 3.12 automáticamente; si se corrió una versión anterior, actualizar el repositorio y repetir el `setup` (el entorno se vuelve a crear). |
| `ERROR: pip's dependency resolver does not currently take into account ...` | Aviso de `pip`: `tt-support-tools` pide `click 8.2.1` y LibreLane 2.4.2 una versión menor que 8.2, así que queda la 8.1.8. No afecta la corrida. |
| `ABC: Error: The network is combinational.` | Mensaje de ABC (dentro de Yosys) al optimizar un bloque sin flip-flops. No es un error: la corrida continúa. |
| `permission denied while trying to connect to the Docker daemon` | El usuario todavía no está en el grupo `docker` en esa terminal: `wsl --shutdown` y abrir Ubuntu otra vez. |
| La corrida parece detenida varios minutos | El ruteo detallado tarda y muestra poco; el avance completo queda en `~/tt_run.log`. |
| `cannot connect to display :0` al abrir KLayout u OpenROAD | `xhost +local:docker`. |
