# riscv-vlsi

**femto_UN** es un procesador RISC-V que se diseñó, se simuló y se **fabricó como chip real** con [Tiny Tapeout](https://tinytapeout.com/chips/ttsky25b/) (SkyWater 130 nm), en la Universidad Nacional de Colombia. Este repositorio enseña a hacer todo ese camino **solo con herramientas libres**, desde Windows, Ubuntu o Debian.

![Layout 3D del femto_UN fabricado](asic/femto_UN_ttsky25b/img/vista_general_3d.png)

## Empieza aquí

Los pasos van en orden y cada uno lleva a un capítulo de la guía.

| Paso | Qué se hace | Capítulo |
|:---:|---|---|
| 1 | Instalar las herramientas | [Instalación](docs/guide/01_instalacion.md) |
| 2 | Simular el procesador y ver "Hello World" | [Simulación](docs/guide/02_simulacion.md) |
| 3 | Mirar las señales por dentro | [GTKWave](docs/guide/03_gtkwave.md) |
| 4 | Probar el procesador automáticamente con Python | [cocotb](docs/guide/04_cocotb.md) |
| 5 | Simular los periféricos (multiplicador, divisor, memorias) | [Periféricos](docs/guide/05_perifericos.md) |
| 6 | Convertir el diseño en compuertas | [Síntesis](docs/guide/06_sintesis.md) |
| 7 | Cargarlo en la FPGA Tang Primer 20K | [FPGA](docs/guide/07_fpga.md) |
| 8 | Generar el layout del chip (GDS) | [Tiny Tapeout](docs/guide/08_gds.md) |

Para comprobar que todo quedó instalado: `bash docs/guide/verificar_entorno.sh`.

## Material de estudio

La teoría está en el libro **[Diseño de Sistemas Digitales](docs/book/README.md)** de Carlos Iván Camargo Bareño (licencia CC BY-SA), con una tabla que indica qué sección leer en cada capítulo de la guía.

## Lo que ya se logró

- **El chip se fabricó:** layout, vistas 3D y métricas → [`asic/femto_UN_ttsky25b/`](asic/femto_UN_ttsky25b/)
- **El chip funciona:** imprime "Hello World" por la UART y lee y escribe una memoria RAM externa → [`hardware_tests/chip_femto_UN/`](hardware_tests/chip_femto_UN/)
- **Versión mejorada en FPGA:** un solo bus SPI e interrupciones, probada en la Tang Primer 20K → [`hardware_tests/fpga_tang20k_v2/`](hardware_tests/fpga_tang20k_v2/)
- **Informe técnico de las pruebas** → [PDF](reports/femto_UN_tests/informe_pruebas_femto_UN.pdf)

## ¿Dónde está cada cosa?

| Carpeta | Qué hay |
|---|---|
| [`docs/guide/`](docs/guide/) | La guía paso a paso |
| [`docs/book/`](docs/book/) | El libro Diseño de Sistemas Digitales |
| [`design/`](design/) | El código Verilog: el diseño fabricado, la versión mejorada, los periféricos y los ejemplos (FPGA y cocotb) |
| [`asic/`](asic/) | El chip fabricado con Tiny Tapeout |
| [`hardware_tests/`](hardware_tests/) | Pruebas en hardware real: fotos, capturas y analizador lógico |
| [`reports/`](reports/) | Informes técnicos |

Estado de los objetivos del proyecto: [`docs/objetivos.md`](docs/objetivos.md).

## Cómo colaborar

Cada actividad se trabaja como **Issue → Rama → Pull Request → Revisión → `main`**. Ver la [guía de colaboración](docs/flujo_colaboracion.md) y el [Project](https://github.com/orgs/Femto-UN/projects/2).

## Créditos

- Diseño original del femto_UN: Carlos Iván Camargo Bareño ([cicamargoba/femto_UN](https://github.com/cicamargoba/femto_UN), [cicamargoba/VLSI](https://github.com/cicamargoba/VLSI)).
- Núcleo FemtoRV32: Bruno Levy ([learn-fpga](https://github.com/BrunoLevy/learn-fpga)).
- Fabricación: [Tiny Tapeout](https://tinytapeout.com).
