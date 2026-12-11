# 3. Formas de onda con GTKWave

La consola dice si el programa funcionó; **GTKWave** muestra *por qué*. Cada simulación guarda un archivo `.vcd` con el valor de cada señal en cada instante, y GTKWave lo dibuja como un analizador lógico: reloj, chip select de las memorias, datos del bus SPI, la línea TXD de la UART, los registros del procesador.

**Antes de empezar:** una simulación corrida ([capítulo 2](02_simulacion.md)).

## 3.1 Abrir las formas de onda

Después de `make sim`, en la misma carpeta:

```bash
make ver
```

GTKWave abre con las señales ya organizadas por secciones (reloj, procesador, bus SPI, memorias, UART, registros); no hace falta buscarlas en el árbol.

| Comando | Abre las ondas de | Vista |
|---|---|---|
| `make ver` | `make sim` (RTL) | `tt_um_femto_sim.gtkw` |
| `make ver_cocotb` | `make cocotb` ([capítulo 4](04_cocotb.md)) | `tt_um_femto_cocotb.gtkw` |
| `make ver_post` | `make sim_post` ([capítulo 6](06_sintesis.md)) | `tt_um_femto_post.gtkw` |
| `make ver_gl` | `make tt_um_femto` ([capítulo 8](08_gds.md)) | `tt_um_femto_gl.gtkw` |

Los periféricos del [capítulo 5](05_perifericos.md) tienen también su `make ver...` con su vista.

## 3.2 Vistas ya preparadas (`.gtkw`)

Un archivo `.gtkw` guarda qué señales mostrar, en qué orden y en qué formato (binario, hexadecimal, decimal o ASCII). Los `make ver...` le pasan a GTKWave el archivo de ondas y su `.gtkw`. Si se agregan o quitan señales en GTKWave, *File → Write Save File* guarda la vista para la próxima vez.

---

*En preparación:* recorrido por las señales importantes (arranque, lectura de la flash, escritura en la RAM, UART) con capturas.
