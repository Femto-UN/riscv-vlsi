# riscv-vlsi

Diseño, verificación e implementación de microcontroladores RISC-V y flujos de diseño digital, en la Universidad Nacional de Colombia.

El punto de partida es **femto_UN**, un microcontrolador basado en el núcleo RISC-V [FemtoRV32 Quark](https://github.com/BrunoLevy/learn-fpga) (RV32I) de Bruno Levy, diseñado por el profesor Carlos Iván Camargo Bareño y **fabricado** en el shuttle **TTSKY25b** de [Tiny Tapeout](https://tinytapeout.com/chips/ttsky25b/) sobre el proceso SkyWater 130 nm. El procesador lee su programa desde una memoria flash SPI externa, usa una RAM SPI externa y se comunica por UART.

![Layout 3D del femto_UN fabricado](asic/femto_UN_ttsky25b/img/vista_general_3d.png)

## Resultados

- **Diseño fabricado:** diagrama del RTL, vistas 2D y 3D del layout y métricas de implementación → [`asic/femto_UN_ttsky25b/`](asic/femto_UN_ttsky25b/)
- **El chip funciona en hardware:** arranque con flash emulada, `Hello World from femto UN` por UART y lectura, escritura y persistencia en una RAM FM25V02 → [`hardware_tests/chip_femto_UN/`](hardware_tests/chip_femto_UN/)
- **Informe técnico de las pruebas** → [PDF](reports/femto_UN_tests/informe_pruebas_femto_UN.pdf) · [fuentes](reports/femto_UN_tests/)

## Guía paso a paso

Para instalar las herramientas y aprender a simular, sintetizar e implementar el procesador en Windows (WSL), Ubuntu o Debian: **[guía del flujo de diseño](docs/guide/README.md)**.

## Estado por objetivo

| Objetivo | Issue | Dónde | Estado |
|---|---|---|---|
| OE1. Entorno de verificación open-source | [#9](https://github.com/Femto-UN/riscv-vlsi/issues/9) | [`design/vlsi/`](design/vlsi/) | Simulaciones con Icarus Verilog y cocotb existentes; falta documentarlas y recopilar sus resultados |
| OE2. Microcontrolador RISC-V con periféricos | [#10](https://github.com/Femto-UN/riscv-vlsi/issues/10) | [`design/`](design/) | RTL fabricado documentado; falta el documento de arquitectura, subir las mejoras (bus SPI compartido e interrupciones) y los reportes de síntesis |
| OE3. Documentación y material educativo | [#11](https://github.com/Femto-UN/riscv-vlsi/issues/11) | [`reports/`](reports/) | Informe de pruebas publicado ([PDF](reports/femto_UN_tests/informe_pruebas_femto_UN.pdf)); falta el inventario del material educativo |
| OE4. Implementación y validación en FPGA | [#12](https://github.com/Femto-UN/riscv-vlsi/issues/12) | — | Pendiente de subir el flujo y las pruebas en la Tang Primer 20K |
| OE5. Fabricación con Tiny Tapeout | [#13](https://github.com/Femto-UN/riscv-vlsi/issues/13) | [`asic/`](asic/), [`hardware_tests/`](hardware_tests/) | Diseño fabricado y pruebas del chip documentados; falta el reporte de DRC/LVS |
| OE6. Revisión del área de electrónica digital | [#14](https://github.com/Femto-UN/riscv-vlsi/issues/14) | — | A cargo del equipo docente |

El avance detallado de cada objetivo y sus actividades está en el Project [RISC-V Desarrollo y Seguimiento](https://github.com/orgs/Femto-UN/projects/2).

## Estructura del repositorio

```
riscv-vlsi/
├── design/                   Código RTL de los procesadores
│   ├── femto_UN_fabricated/  Diseño enviado a fabricación (referencia)
│   └── vlsi/                 Base para las mejoras del procesador
├── asic/                     Fabricación con Tiny Tapeout
│   └── femto_UN_ttsky25b/    Layout, vistas 3D, RTL y métricas del diseño fabricado
├── hardware_tests/           Pruebas en hardware real
│   └── chip_femto_UN/        Fotos, capturas y sesiones de PulseView
├── reports/                  Documentos técnicos
└── docs/                     Guía del flujo de diseño y guía de colaboración
```

| Carpeta | Contenido |
|---|---|
| [`design/`](design/) | Código RTL: el diseño fabricado y la base para las mejoras |
| [`asic/`](asic/) | Fabricación con Tiny Tapeout |
| [`hardware_tests/`](hardware_tests/) | Pruebas en hardware real |
| [`reports/`](reports/) | Informes técnicos |
| [`docs/`](docs/) | [Guía del flujo de diseño](docs/guide/README.md) y guía de colaboración |

## Cómo colaborar

El trabajo se organiza con el flujo **Issue → Rama → Pull Request → Revisión → Integración en `main`**, descrito en la [guía de colaboración](docs/flujo_colaboracion.md). Cada actividad es un sub-issue de su objetivo en el [Project](https://github.com/orgs/Femto-UN/projects/2).

## Créditos

- Diseño original del femto_UN: Carlos Iván Camargo Bareño ([cicamargoba/femto_UN](https://github.com/cicamargoba/femto_UN), [cicamargoba/VLSI](https://github.com/cicamargoba/VLSI)).
- Núcleo FemtoRV32: Bruno Levy ([learn-fpga](https://github.com/BrunoLevy/learn-fpga)).
- Fabricación: [Tiny Tapeout](https://tinytapeout.com).
