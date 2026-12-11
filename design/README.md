# Diseños

Código RTL de los procesadores del proyecto.

| Carpeta | Contenido |
|---|---|
| [`femto_UN_fabricated/`](femto_UN_fabricated/) | Copia del repositorio [cicamargoba/femto_UN](https://github.com/cicamargoba/femto_UN): el diseño enviado a fabricación en Tiny Tapeout. Su RTL no se modifica; es la referencia. Ver su [`ORIGEN.md`](femto_UN_fabricated/ORIGEN.md). |
| [`fpga_tang20k/led_blink/`](fpga_tang20k/led_blink/) | Primer ejemplo en la FPGA Tang Primer 20K: LED blink con el flujo libre del OSS CAD Suite (Yosys, nextpnr, gowin_pack y openFPGALoader). |
| [`vlsi/`](vlsi/) | Copia del repositorio [cicamargoba/VLSI](https://github.com/cicamargoba/VLSI): base para las mejoras del procesador (simulaciones con Icarus Verilog y cocotb, flujo OpenLane y suite de verificación). Ver su [`ORIGEN.md`](vlsi/ORIGEN.md). |

El diseño fabricado corresponde al commit `baab83f` de `cicamargoba/femto_UN`. La copia de `femto_UN_fabricated/` es del commit `b28ff83`, posterior, y solo difiere en `src/MappedSPIFlash.v`.

Resultados de todas las simulaciones con Icarus Verilog 12 y 13, y los cambios que se hicieron para que corran con las dos versiones: [`RESULTADOS_SIMULACION.md`](RESULTADOS_SIMULACION.md).
