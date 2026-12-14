# Utilidades comunes de simulación

Archivos que comparten las simulaciones de `vlsi/tinytapeout/`, sus periféricos (`cores/`) y la suite de `femto_UN_fabricated/verification/`.

## `tb_limite.v`: límite de tiempo

Módulo que se instancia en los testbenches en Verilog (RTL y post-síntesis) para que ninguna simulación corra indefinidamente ni llene el disco con el VCD.

- Decodifica la TXD del procesador y muestra lo que envía por la UART (en las simulaciones con `-DBENCH` lo imprime `femto.v`).
- Termina la simulación con `OK` cuando se cumple el objetivo, más `MARGEN` ciclos:
  - con `BYTES_OBJETIVO > 0`, cuando la UART ya envió esa cantidad de bytes;
  - si no, cuando el testbench pone `fin_estimulos = 1` y la UART lleva `MARGEN` ciclos sin transmitir.
- Si se llega a `MAX_CICLOS` la corta con `TIMEOUT` (protección por si el programa se cuelga).
- Si la UART no envió nada, termina con `AVISO`.
- Si se da `TEXTO`, compara los primeros `BYTES_OBJETIVO` caracteres con ese texto: `OK: llegó "..."` si coinciden y `ERROR: se esperaba "..." y llegó "..."` si no. Sin `TEXTO` solo cuenta los caracteres.

| Parámetro | Uso |
|---|---|
| `MAX_CICLOS` | corte de seguridad; se fija en unas 1.2 veces lo que dura la simulación cuando funciona |
| `MARGEN` | ciclos de más después de cumplir el objetivo |
| `CICLOS_POR_BIT` | ciclos de reloj por bit de la UART (208 en el femto_UN) |
| `BYTES_OBJETIVO` | bytes que debe enviar el programa (0: se usa el silencio tras `fin_estimulos`) |
| `MOSTRAR` | 1: imprime lo recibido por la UART |
| `TEXTO` | texto esperado, hasta 64 caracteres (0: no se revisa) |

Ejemplo (`tinytapeout/tt_um_femto_TB.v`): el programa envía `Hello World` (11 caracteres) en bucle; `TEXTO = "Hello World"` y `BYTES_OBJETIVO = 11`, así que la simulación revisa el texto, termina en unos 97 000 ciclos y `MAX_CICLOS = 125000`. Como la post-síntesis ejecuta los mismos ciclos que la RTL, el mismo límite sirve para las dos.

## `salidas.mk`: carpeta de salidas (`OUT`)

Ejecutables, VCD, netlists y resultados se generan fuera del repositorio, en la carpeta `OUT`. Cada Makefile la define en una línea visible, antes de incluir `salidas.mk`:

```make
OUT ?= /tmp/$(TOP)
include ../sim_common/salidas.mk
```

| Carpeta | `OUT` |
|---|---|
| `tinytapeout/` | `/tmp/tt_um_femto` |
| `tinytapeout/cores/*` | `/tmp/mult`, `/tmp/div`, `/tmp/mult_32`, `/tmp/div_16`, `/tmp/peripheral_div`, `/tmp/perip_dpram`, `/tmp/spi_flash` |
| `ejemplos/cocotb_contador/` | `/tmp/cocotb_contador` |
| `ejemplos/sintesis_contador/` | `/tmp/sintesis_contador` |
| `femto_UN_fabricated/verification/` | `/tmp/femto_UN_verificacion` |

Se cambia al llamar a make: `make sim OUT=/tmp/otra_carpeta`. `salidas.mk` revisa `OUT` antes de correr nada y se detiene con un mensaje claro si:

- está vacía o tiene espacios;
- es una carpeta que `make clean` no debe borrar (`/`, `/tmp`, la carpeta personal, la del Makefile o la del repositorio);
- no se puede escribir en ella, por ejemplo porque la creó otro usuario en un computador compartido (se usa entonces `make OUT=/tmp/${USER}_tt_um_femto` o similar).

Una ruta relativa (`OUT=salidas`) se convierte en absoluta. Lo que se quiera conservar se copia al repositorio: `/tmp` puede borrarse al reiniciar. Las formas de onda se abren con los objetivos `make ver...` de cada carpeta, que cargan su vista `.gtkw` con las señales ya puestas, y `make clean` borra también esa carpeta.
