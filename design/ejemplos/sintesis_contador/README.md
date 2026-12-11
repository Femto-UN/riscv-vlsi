# Síntesis del contador

Ejemplo del [capítulo 6 de la guía](../../../docs/guide/06_sintesis.md#62-primer-ejemplo-sintetizar-el-contador): sintetiza con Yosys el contador de [`../cocotb_contador/contador.v`](../cocotb_contador/contador.v).

```bash
make                   # síntesis genérica: compuertas y flip-flops de Yosys
make sky130            # con las celdas de SkyWater 130 nm (la primera vez descarga la librería, 13 MB)
make sky130 ANCHO=16   # el mismo contador con 16 bits
make clean
```
