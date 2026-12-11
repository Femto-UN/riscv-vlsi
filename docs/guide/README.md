# Guía del flujo de diseño del femto_UN

Guía paso a paso para trabajar con el procesador RISC-V femto_UN usando solo herramientas libres: desde la simulación del Verilog hasta la implementación en FPGA y la generación del layout (GDS) para fabricar con Tiny Tapeout. Sirve para **Windows (WSL)**, **Ubuntu** y **Debian**.

![Así se arma la simulación cocotb del femto_UN](img/cocotb_femto_UN_bus_unico.svg)

## Capítulos

| # | Capítulo | Qué se aprende |
|---|---|---|
| 1 | [Instalación del entorno](01_instalacion.md) | Instalar OSS CAD Suite, cocotb, el compilador RISC-V, Gowin, Docker y el entorno de Tiny Tapeout; conectar la Tang Primer 20K |
| 2 | Simulación con Icarus Verilog *(en preparación)* | Correr el testbench del procesador y leer lo que imprime la UART |
| 3 | Formas de onda con GTKWave *(en preparación)* | Para qué sirven, cómo abrir los `.gtkw` y qué señales mirar |
| 4 | Pruebas con cocotb *(en preparación)* | Cómo se arma la simulación del diagrama de arriba, cómo correrla y leer los resultados |
| 5 | Periféricos *(en preparación)* | Multiplicador, divisor, UART, memorias SPI y doble puerto: para qué sirve cada uno y cómo se simula |
| 6 | Síntesis y simulación post-síntesis *(en preparación)* | Yosys y la simulación con las celdas de SkyWater 130 nm |
| 7 | Implementación *(en preparación)* | Bitstream para la Tang Primer 20K y GDS con el flujo de Tiny Tapeout |

## Antes de empezar

- Los comandos se escriben en la terminal de Linux (en Windows, la terminal de Ubuntu de WSL).
- Las rutas se dan desde la raíz del repositorio clonado en `~/riscv-vlsi`.
- Para comprobar que todo está instalado: `bash docs/guide/verificar_entorno.sh`.
- Los resultados de todas las simulaciones con Icarus Verilog 12 y 13 están en [`design/RESULTADOS_SIMULACION.md`](../../design/RESULTADOS_SIMULACION.md).
