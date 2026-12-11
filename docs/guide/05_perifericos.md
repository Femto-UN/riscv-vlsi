# 5. Periféricos

El procesador se comunica con el mundo por **periféricos**: bloques que se leen y escriben como si fueran memoria. Cada uno tiene su propio testbench para probarlo por separado, antes de conectarlo al procesador.

**Antes de empezar:** OSS CAD Suite instalado ([capítulo 1](01_instalacion.md)).

## 5.1 Periféricos y cómo simularlos

Los periféricos están en `design/vlsi/tinytapeout/cores/` (hay una copia igual en `design/vlsi/femtoRV/cores/`).

| Carpeta | Periférico | Comando |
|---|---|---|
| `mult/` | Multiplicador | `make sim` (bloque) · `make sim_per` (como periférico) |
| `div/` | Divisor | `make sim` · `make sim_per` |
| `mult_ASM/` | Multiplicador con máquina de estados | `make iversim` · `make simcontrol` (solo la máquina de estados) |
| `divider_ASM/` | Divisor con máquina de estados | `make iversim` |
| `divider_ASM/div_16/` | Divisor de 16 bits | `make iversim` · `make simcontrol` |
| `dpRAM/` | Memoria de doble puerto | `make iversim` |
| `spi_flash/` | Controlador de la flash SPI | `make -f Makefile.lattice sim` |

Estas simulaciones abren GTKWave al terminar. Los `simcontrol` y el de `dpRAM` imprimen `OK` en la consola si la prueba pasa.

La UART y los controladores de memoria SPI del diseño fabricado también tienen pruebas con cocotb en `design/vlsi/femto_UN/test` (`make unit`).

---

*En preparación:* para qué sirve cada periférico, cómo se conecta al procesador (mapa de direcciones y chip select) y qué mirar en las ondas.
