# 8. Layout del chip (GDS) con Tiny Tapeout

El **GDS** es el archivo con el layout del chip: las capas de metal, polisilicio y difusión que la fábrica usa para hacer las máscaras. Para llegar a él, **LibreLane** toma el Verilog y hace, en orden:

```
Verilog ──► síntesis ──► ubicación de celdas ──► árbol de reloj ──► ruteo ──► DRC / LVS ──► GDS
            (Yosys)       (OpenROAD)              (OpenROAD)        (OpenROAD)  (Magic, KLayout, Netgen)
```

Todo sobre el PDK **sky130A** de SkyWater 130 nm, el proceso en el que se fabricó el femto_UN con Tiny Tapeout (shuttle TTSKY25b).

**Antes de empezar:** Docker y el entorno de Tiny Tapeout instalados ([sección 1.8](01_instalacion.md#18-entorno-de-tiny-tapeout-gds)).

## 8.1 GDS del chip fabricado

Con el entorno preparado por `create_SDK_TinyTapeOut.sh docker setup`, el mismo script genera el GDS del commit fabricado (`cicamargoba/femto_UN`, `baab83f`):

```bash
cd ~/riscv-vlsi/design/vlsi/Docs
./create_SDK_TinyTapeOut.sh docker run
```

Tarda entre 15 y 30 minutos según el computador. Al terminar, el script indica dónde quedaron los resultados:

| Resultado | Ruta |
|---|---|
| GDS final | `~/ttsky25b-sdk/docker/femto_UN/runs/wokwi/final/gds/tt_um_femto.gds` |
| Netlist post-layout (con alimentación) | `~/ttsky25b-sdk/docker/femto_UN/runs/wokwi/final/pnl/tt_um_femto.pnl.v` |
| Carpeta completa de la corrida | `~/ttsky25b-sdk/docker/femto_UN/runs/wokwi/` |
| Archivos de envío a Tiny Tapeout | `~/ttsky25b-sdk/docker/femto_UN/tt_submission/` |

Otras opciones del script:

| Comando | Qué hace |
|---|---|
| `./create_SDK_TinyTapeOut.sh docker info` | Muestra versiones y rutas sin instalar nada |
| `./create_SDK_TinyTapeOut.sh docker all` | Prepara el entorno y genera el GDS en un solo paso |
| `./create_SDK_TinyTapeOut.sh native all` | Lo mismo sin Docker, con un entorno Nix |
| `TT_SDK_ROOT=/otra/ruta ./create_SDK_TinyTapeOut.sh docker all` | Instala el entorno en otra carpeta |

Las métricas, el DRC/LVS y las vistas 2D y 3D del diseño fabricado están en [`asic/femto_UN_ttsky25b/`](../../asic/femto_UN_ttsky25b/).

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
