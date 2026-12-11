# Origen de esta carpeta

Copia del repositorio **[cicamargoba/VLSI](https://github.com/cicamargoba/VLSI)**, donde se desarrollan las mejoras del procesador femto_UN. Esta carpeta se reorganizará progresivamente según los objetivos del proyecto.

| Dato | Valor |
|---|---|
| Repositorio original | https://github.com/cicamargoba/VLSI |
| Commit copiado | `d9c065f82681db04c25e5e15a3b7f012a2134f36` |
| Fecha del commit | 2026-10-28 |
| Autor | Carlos Iván Camargo Bareño |

## Contenido excluido

Para no redistribuir material de terceros en un repositorio público, se excluyó:

- **`reference/`**: copias de repositorios y páginas de otros autores (ITA-CORES, ttsky25b-femtorv-soc). Se consultan en sus fuentes originales o en el repositorio original.
- **PDFs de `Docs/`** (17 archivos): manuales y libros de herramientas (VCS, HSPICE, Verilog, OpenLane, entre otros). Siguen disponibles en `Docs/` del repositorio original.

El resto de `Docs/` (diagramas, scripts y capturas propias) sí se copió.

## Observaciones

- Se copiaron los archivos sin el historial de git; el historial completo está en el repositorio original.
- `femtoRV/OpenLane/src/magic` no se copió: en el repositorio original es una referencia a submódulo sin `.gitmodules`.

## Limpieza (diciembre de 2026)

Se quitó lo que ya no usa ningún flujo del repositorio. Sigue disponible en el repositorio original:

- `femtoRV/`: versión anterior del SoC (dos buses SPI) con el flujo de OpenLane 1, resultados de síntesis y simulaciones SPICE. La reemplazan `tinytapeout/` y el flujo de Tiny Tapeout con LibreLane.
- Archivos sueltos de la raíz (`femto.v`, `MappedSPIRAM.v`, `readme_cain`, `readme_openlane.txt`, `test_tiny_TO_chip`).
- En `femto_UN/src/`, el RTL que no usa el procesador mejorado (núcleos sin interrupciones, controladores de dos buses, multiplicador y BRAM).
- En `tinytapeout/`, la copia vieja de `femto.v`, modelos de celdas repetidos y vistas de GTKWave de la versión de dos buses.
- En `tinytapeout/cores/`, núcleos alternativos (`cpu/`), copias que no se usan (`bram/`, `uart/`), versiones viejas de los controladores y resultados de síntesis.

La suite de verificación del diseño fabricado (`femto_UN/test/`) se movió a [`../femto_UN_fabricated/verification/`](../femto_UN_fabricated/verification/).
