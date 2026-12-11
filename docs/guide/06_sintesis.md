# 6. Síntesis y simulación post-síntesis

La **síntesis** convierte el Verilog en un circuito de compuertas y flip-flops. Con las celdas de una tecnología real (SkyWater 130 nm) se obtiene un netlist que se puede volver a simular para comprobar que se comporta igual que el RTL.

**Antes de empezar:** OSS CAD Suite instalado; para la post-síntesis en sky130, el PDK ([sección 1.8](01_instalacion.md#18-entorno-de-tiny-tapeout-gds)).

## 6.1 Ver el circuito

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make svg
```

Yosys lee el RTL y netlistsvg dibuja los bloques del SoC y sus conexiones en `femto.svg`.

## 6.2 Síntesis con las celdas de SkyWater 130 nm

```bash
make sintesis
```

Yosys convierte el procesador en celdas de la librería `sky130_fd_sc_hd` y muestra el número de celdas y el área (unas 10 100 celdas y 77 500 µm²). El netlist (`tt_um_femto_sky.v`) y el reporte de área (`sintesis_area.txt`) quedan en la carpeta de salidas en RAM.

## 6.3 Simulación post-síntesis

```bash
make sim_post
make ver_post
```

Simula el netlist sintetizado con el mismo testbench del capítulo 2. Debe enviar el mismo `Hello World` y terminar en los mismos 102 190 ciclos que el RTL: así se comprueba que la síntesis no cambió el comportamiento.

El PDK se busca en `~/ttsky25b-sdk/docker/pdk`, donde lo deja el script de la sección 1.8; otra ruta se indica con `make sintesis PDK_ROOT=<ruta>`.

---

*En preparación:* qué hace cada paso de la síntesis, cómo leer el reporte de área y por qué la simulación post-síntesis tarda más.
