# vlsi — base del procesador mejorado

Copia depurada del repositorio [cicamargoba/VLSI](https://github.com/cicamargoba/VLSI) (ver [`ORIGEN.md`](ORIGEN.md), con la lista de lo que se quitó), donde se desarrollan las mejoras del femto_UN: bus SPI único, interrupciones, pruebas con cocotb y flujos de síntesis.

La instalación de las herramientas y el uso paso a paso están en la **[guía del flujo de diseño](../../docs/guide/README.md)**.

## Qué hay en cada carpeta

| Carpeta | Contenido | Capítulo de la guía |
|---|---|---|
| [`femto_UN/src/`](femto_UN/src/) | RTL del procesador mejorado (bus SPI único e interrupciones). Arquitectura y cambios: [`femto_UN/README.md`](femto_UN/README.md) | — |
| [`tinytapeout/`](tinytapeout/) | Simulación del SoC: testbench en Verilog (`make sim`), pruebas con cocotb (`make cocotb`), síntesis y post-síntesis (`make sintesis`, `make sim_post`) y netlist post-layout del chip fabricado (`make tt_um_femto`) | [2](../../docs/guide/02_simulacion.md), [3](../../docs/guide/03_gtkwave.md), [4](../../docs/guide/04_cocotb.md), [6](../../docs/guide/06_sintesis.md), [8](../../docs/guide/08_gds.md) |
| [`tinytapeout/cores/`](tinytapeout/cores/) | Periféricos con sus testbenches (multiplicador, divisor, memoria de doble puerto, controlador de la flash SPI) y los modelos de las memorias SPI | [5](../../docs/guide/05_perifericos.md) |
| [`tinytapeout/firmware/`](tinytapeout/firmware/) | Programas en ensamblador y C para el procesador | [1.6](../../docs/guide/01_instalacion.md#16-compilador-risc-v) |
| [`femto_UN/fpga/`](femto_UN/fpga/) | El procesador en la Tang Primer 20K (OSS CAD Suite o Gowin), con la flash de la placa tester o un ESP32-C6 que la emula | [7](../../docs/guide/07_fpga.md) |
| [`sim_common/`](sim_common/) | Límite de ciclos (`tb_limite.v`) y carpeta de salidas `OUT` (`salidas.mk`) que comparten las simulaciones | [2](../../docs/guide/02_simulacion.md) |
| [`../femto_UN_fabricated/verification/`](../femto_UN_fabricated/verification/) | Suite de verificación del diseño fabricado (cocotb, 98 pruebas en 5 niveles) | — |
| [`Docs/`](Docs/) | Diagramas del flujo VLSI, diagramas de señales SPI y el script del entorno de Tiny Tapeout (`create_SDK_TinyTapeOut.sh`) | [8](../../docs/guide/08_gds.md) |

## Bugs SPI del diseño fabricado (`tt_um_femto`)

El diseño fabricado presenta tres bugs en las interfaces SPI, que la versión mejorada corrige:

**Bug 1: 65 flancos de SCK y skew CS_N/SCK.** `MappedSPIFlash` genera 65 flancos de SCK mientras CS_N está bajo. El modelo `spiflash.v` muestrea en **negedge** SCK y descarta el bit 65 incompleto. La flash física muestrea en **posedge** SCK. Cuando CS_N baja simultáneamente con SCK (transacciones 1 y 2), el setup es casi nulo y la flash lee 0x06 (WREN) en lugar de 0x03 (READ). Desde la transacción 3, SCK está estable y la flash lee correctamente 0x03.

**Bug 2: captura de 31 bits en lectura RAM.** `MappedSPIRAM` termina cuando `rcv_bitcount <= 1`, ejecutando solo 31 shifts. El bit 31 de `rcv_data` retiene el valor de la lectura anterior.

**Bug 3: WRITE sin WREN en RAM.** `MappedSPIRAM` envía WRITE 0x02 sin el comando WREN 0x06 previo. El modelo `spiram.v` fuerza WEL=1 artificialmente, ocultando el bug. La FRAM física ignora la escritura.

Documentación y diagramas en [`tinytapeout/Docs/`](tinytapeout/Docs/):

- Análisis detallado: [`bugs_MappedSPIFlash.md`](tinytapeout/Docs/bugs_MappedSPIFlash.md)
- Diagrama flash: [`spi_flash_vcd_findings.svg`](tinytapeout/Docs/spi_flash_vcd_findings.svg)
- Diagrama RAM: [`spi_ram_vcd_findings.svg`](tinytapeout/Docs/spi_ram_vcd_findings.svg)
- Comparación Tx1 vs Tx3: [`spi_flash_tx_comparison.svg`](tinytapeout/Docs/spi_flash_tx_comparison.svg)
- Tres lecturas en secuencia: [`spi_flash_3reads.svg`](tinytapeout/Docs/spi_flash_3reads.svg)

## Referencias

- [Introduction to ASIC Flow](https://github.com/KanishR1/Introduction-to-ASIC-Flow)
- [Yosys](https://yosyshq.net/yosys/)
- [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- [GTKWave](https://gtkwave.sourceforge.net/)
- [OpenSTA](https://github.com/The-OpenROAD-Project/OpenSTA)
- [OpenLane](https://github.com/The-OpenROAD-Project/OpenLane)
- [Ngspice](https://ngspice.sourceforge.io/)
- [Open PDKs](https://github.com/RTimothyEdwards/open_pdks)
