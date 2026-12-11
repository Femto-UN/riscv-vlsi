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

## `salidas.mk`: salidas en memoria RAM

Los Makefiles lo incluyen para que ejecutables, VCD y resultados se generen en RAM y no en el disco:

- `/tmp/riscv-vlsi/<carpeta>` si `/tmp` está montado como tmpfs (Fedora);
- `/dev/shm/riscv-vlsi/<carpeta>` en caso contrario (Ubuntu, WSL).

Se cambia con `make sim OUT=otra/carpeta`. El contenido se borra al apagar el computador; lo que se quiera conservar se copia al repositorio. Las formas de onda se abren con los objetivos `make ver...` de cada carpeta, que cargan su vista `.gtkw` con las señales ya puestas, y `make clean` borra también esa carpeta.
