# Objetivos del proyecto

Estado de los objetivos específicos del proyecto HERMES. El avance detallado de cada objetivo y sus actividades está en el Project [RISC-V Desarrollo y Seguimiento](https://github.com/orgs/Femto-UN/projects/2).

| Objetivo | Issue | Dónde | Estado |
|---|---|---|---|
| OE1. Entorno de verificación open-source | [#9](https://github.com/Femto-UN/riscv-vlsi/issues/9) | [`design/vlsi/tinytapeout/`](../design/vlsi/tinytapeout/), [`design/ejemplos/`](../design/ejemplos/), [`design/femto_UN_fabricated/verification/`](../design/femto_UN_fabricated/verification/) | **Completo.** Testbenches con Icarus Verilog que revisan su propio resultado (procesador en RTL, post-síntesis y post-layout, y 11 simulaciones de periféricos), 10 pruebas con cocotb del procesador mejorado, suite de 98 pruebas del diseño fabricado y ejemplos de cocotb y de síntesis. Corren con Icarus Verilog 12, 13 y 14 y con cocotb 2.1. Resultados en [`RESULTADOS_SIMULACION.md`](../design/RESULTADOS_SIMULACION.md) y en los capítulos 2 a 5 de la guía |
| OE2. Microcontrolador RISC-V con periféricos | [#10](https://github.com/Femto-UN/riscv-vlsi/issues/10) | [`design/vlsi/femto_UN/`](../design/vlsi/femto_UN/), [`design/vlsi/tinytapeout/cores/`](../design/vlsi/tinytapeout/cores/) | **Completo.** RTL del diseño fabricado y de la versión mejorada (bus SPI único para la flash y la RAM, interrupciones y UART corregida), con su [documento de arquitectura](../design/vlsi/femto_UN/README.md); periféricos (multiplicador, divisor, memoria de doble puerto) y reportes de síntesis con sky130 en el [capítulo 6](guide/06_sintesis.md) |
| OE3. Documentación y material educativo | [#11](https://github.com/Femto-UN/riscv-vlsi/issues/11) | [`docs/`](.), [`reports/`](../reports/) | **Completo.** Informe técnico de las pruebas ([PDF](../reports/femto_UN_tests/informe_pruebas_femto_UN.pdf)), guía de 8 capítulos y libro del curso. Inventario del material en la sección siguiente |
| OE4. Implementación y validación en FPGA | [#12](https://github.com/Femto-UN/riscv-vlsi/issues/12) | [`design/fpga_tang20k/led_blink/`](../design/fpga_tang20k/led_blink/), [`design/vlsi/femto_UN/fpga/`](../design/vlsi/femto_UN/fpga/), [`hardware_tests/fpga_tang20k_v2/`](../hardware_tests/fpga_tang20k_v2/) | **Completo.** Flujo abierto (Yosys, nextpnr, gowin_pack y openFPGALoader) y flujo con Gowin EDA para la Tang Primer 20K: LED blink y procesador mejorado (6154 LUT4 y Fmax de 42 MHz con el reloj de 24 MHz en el flujo abierto). Validado en hardware con la flash y la RAM de la placa femto_UN tester: saludo, escritura y lectura de la RAM e interrupciones por la UART, con capturas del bus en PulseView. Si no se cuenta con una memoria flash, un ESP32-C6 puede emularla. Paso a paso en el [capítulo 7](guide/07_fpga.md) |
| OE5. Fabricación con Tiny Tapeout | [#13](https://github.com/Femto-UN/riscv-vlsi/issues/13) | [`asic/`](../asic/), [`hardware_tests/chip_femto_UN/`](../hardware_tests/chip_femto_UN/) | **Completo.** Chip fabricado en TTSKY25b (SkyWater 130 nm): layout 2D y 3D, métricas, reportes de DRC (0 violaciones) y LVS (0 errores), y pruebas del chip real (Hello World por la UART, RAM SPI y programa de mayúsculas). El GDS se regenera en un computador personal con las mismas métricas de la corrida oficial ([capítulo 8](guide/08_gds.md)) |
| OE6. Revisión del área de electrónica digital | [#14](https://github.com/Femto-UN/riscv-vlsi/issues/14) | [`docs/guide/`](guide/), [`docs/book/`](book/) | **Completo.** Guía del flujo de diseño con herramientas libres, de la instalación al GDS, probada en Windows (WSL con Ubuntu 26.04) y con un anexo para Fedora 44; cada capítulo indica qué leer del libro del curso |

## Inventario del material educativo

| Material | Para qué sirve | Dónde |
|---|---|---|
| Guía del flujo de diseño (8 capítulos y anexo de Fedora) | Instalar las herramientas y recorrer el flujo completo: simulación, formas de onda, cocotb, periféricos, síntesis, FPGA y GDS | [`docs/guide/`](guide/) |
| Script de verificación del entorno | Comprobar en un solo paso que las herramientas quedaron instaladas | [`docs/guide/verificar_entorno.sh`](guide/verificar_entorno.sh) |
| Libro *Diseño de Sistemas Digitales* (C. I. Camargo, CC BY-SA) | Teoría de cada capítulo de la guía | [`docs/book/`](book/) |
| Ejemplo de cocotb: contador | Primera prueba automática con Python, antes del procesador | [`design/ejemplos/cocotb_contador/`](../design/ejemplos/cocotb_contador/) |
| Ejemplo de síntesis: contador | Ver compuertas genéricas y celdas de sky130 en un diseño pequeño | [`design/ejemplos/sintesis_contador/`](../design/ejemplos/sintesis_contador/) |
| LED blink para la Tang Primer 20K | Primer diseño en la FPGA con el flujo abierto | [`design/fpga_tang20k/led_blink/`](../design/fpga_tang20k/led_blink/) |
| Procesador femto_UN mejorado | Diseño completo para simular, sintetizar y llevar a la FPGA | [`design/vlsi/`](../design/vlsi/) |
| Periféricos con testbench | Prácticas de máquinas de estados, multiplicador, divisor y memorias | [`design/vlsi/tinytapeout/cores/`](../design/vlsi/tinytapeout/cores/) |
| Vistas de GTKWave (`.gtkw`) | Abrir las formas de onda con las señales ya organizadas (`make ver`) | Junto a cada simulación |
| Diagramas del flujo de cocotb y del bus SPI único | Explicar cómo se conectan las pruebas con el procesador | [`docs/guide/img/`](guide/img/) |
| Script del entorno de Tiny Tapeout | Crear el entorno de LibreLane y generar el GDS | [`design/vlsi/Docs/create_SDK_TinyTapeOut.sh`](../design/vlsi/Docs/create_SDK_TinyTapeOut.sh) |
| Informe de pruebas del chip fabricado (LaTeX y PDF) | Ejemplo de informe técnico con montaje, capturas y conclusiones | [`reports/femto_UN_tests/`](../reports/femto_UN_tests/) |
| Evidencias de hardware (fotos, capturas y sesiones de PulseView) | Ver cómo se mide un bus SPI real y compararlo con la simulación | [`hardware_tests/`](../hardware_tests/) |
| Guía de colaboración y plantillas de issues y PR | Trabajar en equipo con Issue → Rama → PR → Revisión | [`docs/flujo_colaboracion.md`](flujo_colaboracion.md), [`.github/`](../.github/) |
