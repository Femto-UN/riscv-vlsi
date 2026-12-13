# Prueba en FPGA del femto_UN v2 (Tang Primer 20K)

Prueba en hardware del procesador mejorado, con bus SPI único e interrupciones, implementado en una FPGA Sipeed Tang Primer 20K Dock. Las memorias son externas y comparten SCK, MOSI y MISO, cada una con su propio CS. La UART se lee con un adaptador FTDI.

Se hicieron dos montajes con el mismo RTL y el mismo bitstream:

| Montaje | Flash | RAM | Resultado |
|---|---|---|---|
| **1. Placa tester** (validación final) | ZD25WQ16B de la placa femto_UN tester, grabada con un CH341A | FM25V02 de la placa tester | Saludo, RAM e interrupciones correctos, sin reinicios; bus capturado con PulseView |
| **2. ESP32-C6** (primera prueba) | ESP32-C6 que emula la flash por software | FM25V02 suelta | Saludo, RAM e interrupciones correctos, con reinicios esporádicos |

El montaje 2 sirve **cuando no se cuenta con una memoria flash**: el ESP32-C6 guarda el programa y responde al comando de lectura como lo haría la flash.

- **Diseño y fuentes:** [`design/vlsi/femto_UN/fpga/`](../../design/vlsi/femto_UN/fpga/): top, pines, scripts (OSS CAD Suite y Gowin), grabación de la flash, emulador de flash y tabla de conexiones.
- **Paso a paso:** [capítulo 7 de la guía](../../docs/guide/07_fpga.md).
- **Simulación previa:** prueba `test_programa_fpga`, en el [capítulo 4 de la guía](../../docs/guide/04_cocotb.md).

## Elementos comunes

| Elemento | Función |
|---|---|
| Tang Primer 20K Dock (GW2A-LV18PG256C8/I7) | Procesador femto_UN v2; PLL de 27 a 24 MHz |
| FM25V02 | RAM SPI (32 KB, dirección de 2 bytes) |
| Adaptador FTDI FT232R | UART a 115 200 baudios |

| Señal | Pin FPGA |
|---|---|
| SCK | T7 |
| MOSI | T8 |
| MISO | P9 |
| CS flash | P8 |
| CS RAM | T6 |
| UART TX / RX | P6 / R8 |

- **Botones:** S0 = reset, S1 = IRQ con antirrebote.
- **LEDs:** L14 = LED del femto, L16 = latido, N14 = actividad de la RAM, N16 = actividad de la flash.
- **Bus:** 30 kHz (`SPI_DIV = 400`) con `SPI_CS_WAIT = 6`. Cada lectura de instrucción tarda unos 2,3 ms.

Salida esperada en la UART (S0 reinicia y cada pulsación de S1 genera una interrupción):

    femto_UN FPGA
    Hello World
    Esperando IRQ...
    IRQ 1
    IRQ 2
    ...

## Montaje 1: flash y RAM de la placa tester

La placa tester tiene dos buses SPI, uno por memoria (la arquitectura del chip fabricado). Para la v2 los dos buses se unen en una protoboard: SCK, MOSI y MISO de la flash con los de la RAM, y un CS para cada memoria. Las dos memorias dejan MISO en alta impedancia cuando su CS está en alto, así que pueden compartir ese cable.

![Montaje: Tang Primer 20K, placa tester, protoboard y FTDI](photos/montaje_placa_tester.jpg)

| Señal | Pin FPGA | Placa tester | Analizador lógico |
|---|---|---|---|
| SCK | T7 | J5 CLK + TP9 (SCK RAM) | D0 |
| MOSI | T8 | J5 MOSI + TP8 (MOSI RAM) | D1 |
| MISO | P9 | J5 MISO + TP7 (MISO RAM) | D2 |
| CS flash | P8 | J5 CS | D3 |
| CS RAM | T6 | TP10 | D4 |
| 3V3 / GND | 3V3 / GND del Dock | J5 3V3 / J5 GND | GND |

**Grabación de la flash.** Se hace fuera del montaje, con el CH341A en el conector J5 (J_PROG) de la placa tester. flashrom no tiene la ZD25WQ16B en su lista, pero la reconoce por SFDP (`SFDP-capable chip`, 2048 kB) y pide un archivo del tamaño de la flash, así que el programa se rellena con `FF` hasta 2 MB (`make imagen` y `make flash` en `design/vlsi/femto_UN/fpga/`). Los primeros bytes de la flash deben ser `13 00 00 00 37 04 40 00` (`nop`, `lui s0, 0x400`). Antes de conectar el CH341A conviene medir que sus líneas trabajen a 3,3 V: algunas versiones sacan 5 V en CS, CLK y MOSI.

La prueba se hizo con el programa `hello_irq.bin` de la [V2 de femto_UN_versiones](https://github.com/dmejiaho/femto_UN_versiones/tree/main/v2_spi_unico_irq), que tiene el mismo RTL y produce la misma salida que el programa de la prueba de cocotb.

### Captura del bus en PulseView

La sesión completa está en [`pulseview/prueba_flash_ram.sr`](pulseview/prueba_flash_ram.sr) (2 MHz, 5 s). Empieza en la primera escritura en la RAM (disparo en el flanco de bajada de CS RAM). Para ver las tramas se agregan dos decodificadores SPI, uno con CS# = CS_FLASH y otro con CS# = CS_RAM (CS activo en bajo, CPOL = 0, CPHA = 0, MSB primero, 8 bits).

**Vista general (5 s).** CS_FLASH está activo casi todo el tiempo: el femto no tiene caché y lee cada instrucción de la flash, incluso en el bucle de espera. CS_RAM solo se mueve en los primeros 450 ms, cuando el programa guarda "Hello World " y lo vuelve a leer. Los dos CS nunca están en bajo al mismo tiempo.

![Vista general de la captura](pulseview/pulseview_general.webp)

**Escrituras en la RAM (0 a 25 ms).** Cada `sw` produce dos tramas: `06` (WREN), el CS sube y luego `02` + 2 bytes de dirección + 4 bytes de dato en *little-endian*.

| Tiempo | MOSI |
|---|---|
| 0 / 0,5 ms | `06` · `02 00 00 48 65 6C 6C` ("Hell") |
| 9,5 / 9,9 ms | `06` · `02 00 04 6F 20 57 6F` ("o Wo") |
| 18,9 / 19,4 ms | `06` · `02 00 08 72 6C 64 20` ("rld ") |
| 23,7 / 24,2 ms | `06` · `02 00 0C 00 00 00 00` (fin de la cadena) |

![Escrituras en la RAM](pulseview/pulseview_escrituras_ram.webp)

**Lecturas de la RAM (38 a 452 ms).** El programa lee la cadena byte por byte con `lbu`. El bus siempre trae la palabra completa, así que cada dirección se lee una vez por letra: `03 00 00` devuelve `48 65 6C 6C`, `03 00 04` devuelve `6F 20 57 6F`, `03 00 08` devuelve `72 6C 64 20` y `03 00 0C` devuelve `00 00 00 00`, que termina el texto.

![Lecturas de la RAM](pulseview/pulseview_lecturas_ram.webp)

**Lecturas de la flash.** Cada trama es `03` + 3 bytes de dirección + 4 bytes de dato; por ejemplo, `03 00 00 DC` devuelve `13 05 15 00` (`addi a0, a0, 1`). Durante los primeros 4 bytes MISO no lleva información: la flash todavía está recibiendo el comando.

![Lecturas de la flash](pulseview/pulseview_flash.webp)

Al comparar las 2 142 lecturas de la flash de la captura con el programa grabado, 2 137 coinciden. Desde los 1 179 ms el procesador queda en el bucle de espera, y a los 2 748, 3 802 y 4 988 ms atiende tres interrupciones (S1), que vuelven con `mret` al bucle. En toda la captura no hay reinicios.

## Montaje 2: ESP32-C6 como flash

Primera prueba del diseño, antes de tener la placa tester. El ESP32-C6 guarda el programa y responde al comando `03h` por software. Las conexiones (pines del ESP32 y de la FM25V02) y los pasos están en el [README del diseño](../../design/vlsi/femto_UN/fpga/README.md).

![Salida en minicom con el ESP32-C6 como flash](captures/minicom_fpga_irq.webp)

La lectura de la flash, la escritura y lectura de la RAM y las interrupciones funcionan. Después de varias interrupciones el saludo `femto_UN FPGA` vuelve a aparecer sin haber presionado S0: son reinicios esporádicos que no aparecen en simulación (12 interrupciones seguidas) ni con la flash real del montaje 1, así que se atribuyen a la emulación por software del ESP32.

## Problemas encontrados y solución

| Problema | Causa | Solución |
|---|---|---|
| Cada letra se repetía unas 25 veces | `tx_wr` era un nivel y, con el bus lento, quedaba activo varios ciclos | `tx_wr` y `rx_ack` pasaron a ser pulsos de un ciclo (`perip_uart.v`) |
| Varios reinicios con una sola pulsación de S0 | Rebote del botón | El reset termina unos 22 ms después de soltar el botón |
| El ESP32 respondía datos corridos y se disparaba su watchdog | El CS quedaba solo 83 ns en alto entre tramas | Estado `DONE` en `MappedSPIBus.v` y espera `SPI_CS_WAIT` antes y después de cada trama |
| Lecturas erróneas del ESP32 | Emulación por software sensible a interrupciones y ruido | En el sketch: MISO en alta impedancia con CS alto, lecturas filtradas (3 valores iguales), interrupciones desactivadas durante cada transacción y contador de errores (comando `p`) |
| Reinicios esporádicos con el ESP32 | Emulación por software de la flash | Con la flash real de la placa tester no aparecen |
| El FTDI no aparecía como `/dev/ttyUSB0` | Faltaba el driver en Fedora | `sudo modprobe ftdi_sio` (paquete `kernel-modules-extra`) |

## Observaciones

- El chip fabricado y la placa tester mantienen la arquitectura de dos buses; esta prueba corresponde a la siguiente versión del procesador, por eso los dos buses de la placa se unen en la protoboard.
- El bus va a 30 kHz porque así se ajustó para el ESP32. Con la flash real podría ir más rápido bajando `SPI_DIV` en `top_tang20k.v`, pero eso no se probó.
