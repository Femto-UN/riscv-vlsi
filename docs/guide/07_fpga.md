# 7. Implementación en la FPGA Tang Primer 20K

Una FPGA es un chip que se puede reconfigurar: el mismo Verilog del procesador se carga en ella y corre en hardware real, con memorias y terminal de verdad, antes de mandar a fabricar.

**Antes de empezar:** OSS CAD Suite instalado y la placa conectada ([sección 1.9](01_instalacion.md#19-conectar-la-tang-primer-20k)).

## 7.1 Primer ejemplo: LED blink

```bash
cd ~/riscv-vlsi/design/fpga_tang20k/led_blink
make detect
make prog
```

Usa solo el OSS CAD Suite (Yosys, nextpnr, gowin_pack, openFPGALoader). Explicación del diseño: [README del ejemplo](../../design/fpga_tang20k/led_blink/README.md).

## 7.2 El femto_UN en la FPGA

| Carpeta | Qué hay |
|---|---|
| [`design/vlsi/femto_UN/fpga/`](../../design/vlsi/femto_UN/fpga/) | Top del procesador para la Tang, pines, scripts de Gowin (`make bitstream`, `make prog`) y el emulador de flash en el ESP32-C6 |
| [`hardware_tests/fpga_tang20k_v2/`](../../hardware_tests/fpga_tang20k_v2/) | La prueba en hardware: montaje, conexiones, capturas del analizador lógico y salida de la UART |

El programa que corre en la FPGA lo genera la prueba 10 de cocotb ([capítulo 4](04_cocotb.md)).

---

*En preparación:* paso a paso del femto_UN en la Tang (bitstream, memoria flash, conexión de la RAM y la UART) y qué se observa.
