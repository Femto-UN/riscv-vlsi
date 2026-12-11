# Libro: Diseño de Sistemas Digitales

**[Abrir el PDF](diseno_sistemas_digitales.pdf)** · Carlos Iván Camargo Bareño, Universidad Nacional de Colombia (versión del 3 de septiembre de 2026). Licencia [Creative Commons CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/).

El libro explica la teoría detrás de lo que se hace en este repositorio: niveles de abstracción y síntesis, sistemas sobre silicio (SoC), periféricos, lógica combinatoria y secuencial en Verilog, máquinas de estados y el procesador RISC-V FemtoRV. La guía se encarga de la práctica: instalar, simular, sintetizar e implementar.

## Qué leer en cada capítulo de la guía

| Capítulo de la guía | Secciones del libro | Carpeta del repositorio |
|---|---|---|
| [2. Simulación](../guide/02_simulacion.md) | 1.9 Flujo de diseño hardware-software · 2.2.6 Flujo para programar el RV32I | `design/vlsi/tinytapeout/` |
| [3. GTKWave](../guide/03_gtkwave.md) | 1.9.1 Simulación · 1.5.4 Simulación del divisor | `design/vlsi/tinytapeout/` |
| [5. Periféricos](../guide/05_perifericos.md) | 1.2 Sistema en silicio · 1.3 Implementación de una tarea con un periférico | `design/vlsi/tinytapeout/cores/` |
| [5. Periféricos](../guide/05_perifericos.md): multiplicador | 1.4.6 Lógica secuencial · 1.4.7 Verilog del multiplicador | `cores/mult/`, `cores/mult_ASM/` |
| [5. Periféricos](../guide/05_perifericos.md): divisor | 1.5 Implementación de un divisor de n bits | `cores/div/`, `cores/divider_ASM/` |
| [5. Periféricos](../guide/05_perifericos.md): máquinas de estados | 3. Máquinas de estados (FSM): tablas, diagramas y síntesis | `cores/mult_ASM/` y `cores/divider_ASM/div_16/` (`make sim_control`) |
| [6. Síntesis](../guide/06_sintesis.md) | 1.1 Niveles de abstracción y síntesis · 1.4 Lógica combinatoria y secuencial | `design/vlsi/tinytapeout/` |
| Procesador femto_UN | 2.2 Arquitectura del RV32I y diagrama de bloques del FemtoRV · 2.2.4 SoC basado en RV32I | `design/vlsi/femto_UN/src/` |
| Memorias SPI | 2.3 Memoria SPI flash como memoria de programa | `design/vlsi/femto_UN/src/MappedSPIBus.v` |
