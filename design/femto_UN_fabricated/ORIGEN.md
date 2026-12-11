# Origen de esta carpeta

Copia exacta del repositorio **[cicamargoba/femto_UN](https://github.com/cicamargoba/femto_UN)**, correspondiente al diseño enviado a fabricación mediante Tiny Tapeout (SkyWater 130 nm).

| Dato | Valor |
|---|---|
| Repositorio original | https://github.com/cicamargoba/femto_UN |
| Commit copiado | `b28ff83f1ba792a73498959afa75af0b4f40dfb5` |
| Fecha del commit | 2026-09-28 |
| Autor del diseño | Carlos Iván Camargo Bareño |
| Módulo top | `tt_um_femto` |

## Reglas

- **El RTL de `src/` no se modifica.** Es la referencia del diseño fabricado.
- Solo se permiten cambios en los scripts de simulación (Makefiles y testbenches) para que corran con las versiones actuales de las herramientas. Cada cambio queda registrado en la sección de observaciones.
- Las mejoras y correcciones se realizan en la carpeta [`design/vlsi/`](../vlsi/) o en las carpetas que se definan para cada objetivo.

## Observaciones

- [`verification/`](verification/) no viene del repositorio original: es la suite de verificación cocotb del diseño fabricado (98 pruebas en 5 niveles), que antes estaba en `design/vlsi/femto_UN/test/`.

- Se copiaron los archivos sin el historial de git; el historial completo está en el repositorio original.
- La carpeta `.github/workflows/` se conserva como registro, pero GitHub Actions no la ejecuta porque solo se leen los workflows ubicados en la raíz del repositorio.
- Para que el diseño compile con Icarus Verilog 13, en `src/femto.v` y `src/femtorv32_quark.v` se movieron al inicio del módulo las declaraciones de señales que se usaban antes de declararse. El circuito no cambia (Yosys produce el mismo netlist RTL). Detalle en [`../RESULTADOS_SIMULACION.md`](../RESULTADOS_SIMULACION.md).
