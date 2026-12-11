# Guía del flujo de diseño del femto_UN

Guía paso a paso para trabajar con el procesador RISC-V femto_UN usando solo herramientas libres: desde la simulación del Verilog hasta la implementación en FPGA y la generación del layout (GDS) para fabricar con Tiny Tapeout. Sirve para **Windows (WSL)**, **Ubuntu** y **Debian**.

Los capítulos van en orden: cada uno usa lo que se instaló o aprendió en los anteriores.

| # | Capítulo | Qué se aprende |
|---|---|---|
| 1 | [Instalación del entorno](01_instalacion.md) | Instalar las herramientas y conectar la Tang Primer 20K |
| 2 | [Simulación con Icarus Verilog](02_simulacion.md) | Simular el procesador y ver el Hello World por la UART |
| 3 | [Formas de onda con GTKWave](03_gtkwave.md) | Mirar las señales del procesador por dentro |
| 4 | [Pruebas automáticas con cocotb](04_cocotb.md) | Probar el procesador con Python: PASS o FAIL sin mirar ondas |
| 5 | [Periféricos](05_perifericos.md) | Simular el multiplicador, el divisor, la memoria de doble puerto y el controlador de la flash |
| 6 | [Síntesis y post-síntesis](06_sintesis.md) | Convertir el Verilog en compuertas y volver a simular |
| 7 | [Implementación en FPGA](07_fpga.md) | Cargar diseños en la Tang Primer 20K |
| 8 | [Layout del chip (GDS)](08_gds.md) | Generar el GDS con el flujo de Tiny Tapeout y simular el netlist final |
| — | [Anexo: Fedora](anexo_fedora.md) | Instalación en Fedora |

La teoría de cada capítulo está en el libro [Diseño de Sistemas Digitales](../book/README.md) de Carlos Iván Camargo Bareño.

## Antes de empezar

- Los comandos se escriben en la terminal de Linux (en Windows, la terminal de Ubuntu de WSL).
- Las rutas se dan desde la raíz del repositorio clonado en `~/riscv-vlsi`.
- Para comprobar que todo está instalado: `bash docs/guide/verificar_entorno.sh`.
- Los resultados esperados de todas las simulaciones están en [`design/RESULTADOS_SIMULACION.md`](../../design/RESULTADOS_SIMULACION.md).
