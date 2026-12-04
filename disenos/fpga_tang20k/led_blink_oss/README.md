# led_blink_oss — LED blink con el OSS CAD Suite en Tang Primer 20K

**Fecha:** 2026-12-02  **Estado:** ✅ Funciona (probado desde WSL)

## Objetivo

Validar el flujo 100 % de código abierto en la **Sipeed Tang Primer 20K Dock**, sin Gowin EDA:

```
Verilog ──► Yosys ──► nextpnr-himbaechel ──► gowin_pack ──► openFPGALoader ──► FPGA
```

Instalación y uso desde Windows: ver [`docs/fpga_wsl.md`](../../../docs/fpga_wsl.md).

> [!WARNING]
> El switch 1 del DIP switch del Dock debe estar en **ON** (hacia abajo) para poder cargar.

## Estructura

```
led_blink_oss/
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

Un contador de 29 bits avanza con el reloj de 27 MHz y sus 6 bits más altos manejan los LEDs (negados, porque los LEDs del Dock encienden en bajo). LED0 cambia cada ~0,31 s y cada LED siguiente va a la mitad de velocidad del anterior.

## Cómo reproducir

```bash
make          # genera build/blink.fs
make prog     # carga en SRAM
make flash    # graba en la flash (permanente)
```

Device y familia para la Primer 20K: `--device GW2A-LV18PG256C8/I7 --vopt family=GW2A-18` en nextpnr y `-d GW2A-18` en gowin_pack.
