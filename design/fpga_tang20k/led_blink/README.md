# led_blink — LED blink con el OSS CAD Suite en la Tang Primer 20K

**Estado:** ✅ Funciona (probado desde Windows con WSL)

## Objetivo

Validar el flujo de implementación en la **Sipeed Tang Primer 20K Dock** solo con herramientas libres del OSS CAD Suite, sin Gowin EDA:

```
Verilog ──► Yosys ──► nextpnr-himbaechel ──► gowin_pack ──► openFPGALoader ──► FPGA
  .v      (síntesis)   (place & route)       (bitstream .fs)    (carga por USB)
```

Es el primer ejemplo de la guía y la plantilla para otros diseños en la FPGA. La instalación de las herramientas y la conexión de la placa (Linux y WSL) están en el [capítulo 1 de la guía](../../../docs/guide/01_instalacion.md#19-conectar-la-tang-primer-20k).

> [!WARNING]
> El **switch 1** del DIP switch de 5 posiciones del Dock debe estar en **ON (hacia abajo)**. Si no, la carga falla (`FAIL`) o se queda detenida en `Erase SRAM`.

## Estructura

```
led_blink/
├── Makefile                  # flujo completo
├── src/blink.v               # contador que maneja los 6 LEDs
└── constraints/tang20k.cst   # asignación de pines
```

## Pines

| Señal | Pin | Descripción |
|---|---|---|
| `clk` | H11 | Oscilador de 27 MHz |
| `led[0]` … `led[5]` | C13, A13, N16, N14, L14, L16 | LED0 a LED5 del Dock |

## Cómo funciona

Un contador de 29 bits avanza con el reloj de 27 MHz y sus 6 bits más altos manejan los LEDs (negados, porque los LEDs del Dock encienden en bajo). LED0 cambia cada ~0,31 s y cada LED siguiente va a la mitad de la velocidad del anterior.

## Cómo reproducir

```bash
cd design/fpga_tang20k/led_blink
make detect   # verifica que la FPGA está conectada (debe mostrar GW2A(R)-18(C))
make          # genera build/blink.fs
make prog     # carga en SRAM (se borra al apagar la placa)
```

| Comando | Qué hace |
|---|---|
| `make` | Sintetiza (Yosys), ubica y enruta (nextpnr) y genera `build/blink.fs` (gowin_pack) |
| `make detect` | Verifica que la FPGA está conectada |
| `make prog` | Carga en SRAM (se borra al apagar la placa) |
| `make flash` | Graba en la flash de la placa (queda permanente) |
| `make clean` | Borra `build/` |

Los 6 LEDs del Dock deben empezar a parpadear, cada uno a la mitad de la velocidad del anterior.

Para un diseño propio se copia esta carpeta y se cambian `TOP`, `SRC` y `CST` en el `Makefile`. Device y familia de la Primer 20K: `--device GW2A-LV18PG256C8/I7 --vopt family=GW2A-18` en nextpnr y `-d GW2A-18` en gowin_pack (`GW2A-18C` corresponde a la Tang Nano 20K).

## Problemas comunes

| Mensaje | Solución |
|---|---|
| `unable to open ftdi device` | La placa no está conectada a Linux: en WSL repetir el `usbipd attach` y comprobar con `lsusb \| grep 0403`; en Linux, revisar la regla de `udev`. |
| `FAIL` o se queda en `Erase SRAM` | Revisar que el switch 1 del DIP switch esté en ON. |
| Avisos `Numpy/Msgspec/fastcrc is not available` | Son inofensivos; se pueden ignorar. |
| El depurador aparece como `FT2232C/D` en `lsusb` | Es normal: el depurador del Dock es un microcontrolador de Sipeed que emula un FTDI. |
