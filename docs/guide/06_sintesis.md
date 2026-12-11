# 6. Síntesis y simulación post-síntesis

La **síntesis** convierte el Verilog en un circuito de compuertas y flip-flops. Con las celdas de una tecnología real (SkyWater 130 nm) se obtiene un netlist que se puede volver a simular para comprobar que se comporta igual que el RTL.

**Antes de empezar:** OSS CAD Suite instalado; para la post-síntesis en sky130, el PDK ([sección 1.8](01_instalacion.md#18-entorno-de-tiny-tapeout-gds)).

## 6.1 Ver el circuito sintetizado

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make svg
```

Yosys sintetiza el procesador y netlistsvg dibuja el circuito en `femto.svg` (por módulos) y `femto_flat.svg` (todo junto).

## 6.2 Simulación post-síntesis

| Carpeta | Comando | Qué hace |
|---|---|---|
| `design/vlsi/tinytapeout/` | `make sim_post_syn_sky` | Sintetiza con las celdas de sky130 y simula el netlist con el mismo testbench del capítulo 2 |
| `design/vlsi/femtoRV/` | `make sim_post_syn_sky` | Lo mismo para la versión `femtoRV` |

El PDK se busca en `~/.volare/sky130A`; otra ruta se indica con `make sim_post_syn_sky PDK_ROOT=<ruta>`.

---

*En preparación:* qué hace cada paso de la síntesis, cómo leer el reporte de área y por qué la simulación post-síntesis tarda más.
