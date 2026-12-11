# 2. Simulación con Icarus Verilog

Simular es hacer funcionar el procesador dentro del computador, ciclo de reloj a ciclo de reloj, sin fabricarlo. Un **testbench** en Verilog le da reloj y reset, imita la memoria flash (donde está el programa) y la RAM, y muestra lo que el procesador envía por la UART.

**Antes de empezar:** OSS CAD Suite instalado ([capítulo 1](01_instalacion.md)).

## 2.1 Primera simulación: Hello World

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make sim
```

El programa (`firmware_flash.hex`) escribe `Hello World ` en la RAM, lo lee y lo envía por la UART. La consola muestra lo que llega por la UART y termina con:

```
[tb_limite] OK: 24 caracteres, terminó en 102190 ciclos
```

La simulación termina sola cuando el programa cumple su objetivo, más un margen de ciclos (módulo `tb_limite`, ver [`design/vlsi/sim_common/README.md`](../../design/vlsi/sim_common/README.md)). Las formas de onda quedan en RAM y se abren con `make ver`, que carga GTKWave con las señales ya puestas ([capítulo 3](03_gtkwave.md)).

## 2.2 Otras simulaciones del procesador

| Carpeta | Comando | Qué simula |
|---|---|---|
| `design/vlsi/tinytapeout/` | `make sim` | Procesador mejorado (bus SPI único) con flash y RAM |
| `design/vlsi/tinytapeout/` | `make tt_um_femto` | Netlist post-layout del chip fabricado ([capítulo 8](08_gds.md)) |
| `design/femto_UN_fabricated/test/` | `make` | Prueba de la plantilla de Tiny Tapeout sobre el diseño fabricado |

Los resultados esperados de todas las simulaciones están en [`design/RESULTADOS_SIMULACION.md`](../../design/RESULTADOS_SIMULACION.md).

---

*En preparación:* qué hace cada parte del testbench (`tt_um_femto_TB.v`), cómo cambiar el programa que ejecuta el procesador y cómo leer lo que imprime la consola.
