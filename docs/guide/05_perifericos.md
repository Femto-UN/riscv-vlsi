# 5. Periféricos

El procesador se comunica con el mundo por **periféricos**: bloques que se leen y escriben como si fueran memoria. Cada uno tiene su propio testbench para probarlo por separado, antes de conectarlo al procesador.

**Antes de empezar:** OSS CAD Suite instalado ([capítulo 1](01_instalacion.md)).

## 5.1 Periféricos y cómo simularlos

Los periféricos están en `design/vlsi/tinytapeout/cores/`. Cada simulación tiene su `make ver...`, que abre GTKWave con las entradas y salidas del testbench y las señales internas del bloque.

| Carpeta | Periférico | Comando |
|---|---|---|
| `mult/` | Multiplicador | `make sim` (bloque) → `make ver` · `make sim_per` (como periférico) → `make ver_per` |
| `div/` | Divisor | `make sim` → `make ver` · `make sim_per` → `make ver_per` |
| `mult_ASM/` | Multiplicador con máquina de estados | `make sim` → `make ver` · `make sim_control` (solo la máquina de estados) → `make ver_control` |
| `divider_ASM/` | Periférico divisor | `make sim_per` → `make ver_per` |
| `divider_ASM/div_16/` | Divisor de 16 bits con máquina de estados | `make sim` → `make ver` · `make sim_control` → `make ver_control` |
| `dpRAM/` | Memoria de doble puerto | `make sim_per` → `make ver_per` |
| `spi_flash/` | Controlador de la flash SPI del chip fabricado | `make sim` → `make ver` |

Los `sim_control` y el de `dpRAM` imprimen `OK` en la consola si la prueba pasa. Las salidas quedan en RAM, como en el capítulo 2.

La UART y los controladores de memoria SPI del diseño fabricado también tienen pruebas con cocotb en `design/femto_UN_fabricated/verification` (`make unit`).

---

*En preparación:* para qué sirve cada periférico, cómo se conecta al procesador (mapa de direcciones y chip select) y qué mirar en las ondas.
