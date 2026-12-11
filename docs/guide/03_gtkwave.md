# 3. Formas de onda con GTKWave

La consola dice si el programa funcionó; **GTKWave** muestra *por qué*. Cada simulación guarda un archivo `.vcd` con el valor de cada señal en cada instante, y GTKWave lo dibuja como un analizador lógico: reloj, chip select de las memorias, datos del bus SPI, la línea TXD de la UART, los registros del procesador.

**Antes de empezar:** una simulación corrida ([capítulo 2](02_simulacion.md)).

## 3.1 Abrir las formas de onda

Después de `make sim`, en la misma carpeta:

```bash
make ver
```

| Comando | Abre las ondas de |
|---|---|
| `make ver` | `make sim` (RTL) |
| `make ver_post` | La simulación post-síntesis |
| `make ver_cocotb` | `make cocotb` ([capítulo 4](04_cocotb.md)) |

## 3.2 Vistas ya preparadas (`.gtkw`)

Un archivo `.gtkw` guarda qué señales mostrar y en qué orden. En `design/vlsi/tinytapeout/`:

| Archivo | Para qué |
|---|---|
| `tt_um_femto_sim.gtkw` | Señales del procesador en la simulación en Verilog |
| `tt_um_femto_cocotb.gtkw` | Las mismas señales más el bus SPI y la frase, en la simulación con cocotb |

En GTKWave se abren con *File → Read Save File*.

---

*En preparación:* recorrido por las señales importantes (arranque, lectura de la flash, escritura en la RAM, UART) con capturas.
