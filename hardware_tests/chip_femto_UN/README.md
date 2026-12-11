# Pruebas del chip femto_UN fabricado

Evidencias de las pruebas realizadas al chip femto_UN en la placa de demostración de Tiny Tapeout, con la placa de pruebas femto_UN tester: fotos del montaje, capturas del analizador lógico y de las terminales, y las sesiones originales de PulseView. La descripción completa de cada prueba está en el informe técnico del proyecto, en [`reports/`](../../reports/). Las vistas del layout y el diagrama del RTL están en [`asic/femto_UN_ttsky25b/`](../../asic/femto_UN_ttsky25b/).

Condiciones comunes a todas las pruebas:

- Reloj del procesador en **100 kHz**, configurado desde la consola de la placa de demostración (`mpremote`).
- Memoria de programa: flash SPI **ZD25WQ16B** de la placa femto_UN tester, grabada con un programador CH341A y `flashrom`.
- Memoria RAM: **FM25V02** (F-RAM SPI de 32 KB) de la placa femto_UN tester.
- UART a **481 baudios**, leída con un adaptador FTDI y `minicom`.

## Contenido

```
chip_femto_UN/
├── photos/                 Montaje físico
├── captures/
│   ├── flash_boot/         Primer arranque y Hello World
│   └── ram/                Prueba de la RAM y programa de mayúsculas
└── pulseview/              Sesiones originales del analizador (.sr)
```

## Montaje

La placa [femto_UN tester v1.0](https://github.com/dmejiaho/femto_UN_versiones/tree/main/placa_tester) va conectada a los tres conectores PMOD de la placa de demostración. Lleva la flash, la RAM, el conector de la UART (J_UART) y puntos de prueba en los dos buses SPI, donde se conecta el analizador lógico.

| Montaje | Placa tester |
|---|---|
| ![](photos/montaje_placa_tester.jpg) | ![](photos/placa_tester.png) |

### Conexiones

| Interfaz | Señal | Pin del chip | Destino | Punto de prueba |
|---|---|---|---|---|
| Flash (ZD25WQ16B) | CS | `uo[2]` | /CS (pin 1) | TP3 |
| | CLK | `uo[5]` | CLK (pin 6) | TP4 |
| | MOSI | `uo[0]` | DI (pin 5) | TP5 |
| | MISO | `ui[0]` | DO (pin 2) | TP6 |
| RAM (FM25V02) | CS | `uo[3]` | /S (pin 1) | TP10 |
| | CLK | `uo[4]` | C (pin 6) | TP9 |
| | MOSI | `uo[1]` | SI (pin 5) | TP8 |
| | MISO | `ui[1]` | Q (pin 2) | TP7 |
| UART (FTDI) | TXD | `uo[7]` | J_UART pin 2 | TP12 |
| | RXD | `ui[2]` | J_UART pin 1 | TP11 |

## Prueba 1: arranque desde la flash y Hello World

| Archivo | Qué muestra |
|---|---|
| `flash_fase2_zoom.png` | Lectura en fase 2: la selección conmuta junto con un pulso del reloj y el comando llega como `06` |
| `flash_fase2_189ms.png` | 64 flancos (1,89 ms) entre dos pulsos de la selección |
| `flash_arranque.png` | Arranque: dos lecturas ignoradas (`06 …`) y reinicio con `03 00 00 00` → `1B 81 A0 00` |
| `hello_minicom.png` | `Hello World from femto UN` en `minicom` y configuración desde `mpremote` |
| `hello_pulseview.png` | Mensaje decodificado en la línea TX junto con el bus de la flash |
| `hello_pulseview_uart.png` | Decodificación de la UART con el mensaje completo |

## Prueba 2: lectura, escritura y persistencia en la RAM

| Archivo | Qué muestra |
|---|---|
| `ram_contador.png` | Ejecuciones sucesivas: el contador E1 sube en cada reinicio; E2 (sin WREN) no cambia |
| `ram_desconexion.png` | Tras perder la conexión con la placa, el contador continúa desde el valor guardado |
| `ram1_l1.png`, `ram1_l2.png` | Lecturas de `0x0000` y `0x1000` |
| `ram1_e1_lectura.png` | Lectura del contador E1 (`01`) |
| `ram1_e1_secuencia.png` | Lectura en fase mala (WREN), escritura del valor 2 y relectura |
| `ram1_e2_lectura.png`, `ram1_e2_escritura.png` | Control E2: escritura sin WREN rechazada, el valor sigue en `…CB` |

## Prueba 3: conversión de texto a mayúsculas

| Archivo | Qué muestra |
|---|---|
| `ram_mayus_terminal.png` | Sesión del programa: texto enviado y respuesta en mayúsculas |
| `ram_mayus_pulseview.png` | Actividad del bus de la RAM durante la conversión |

## Sesiones de PulseView

Se abren con PulseView (*File → Open*). Todas se tomaron a 1 MHz.

| Archivo | Duración | Canales | Contenido |
|---|---|---|---|
| `FLASH_TX.sr` | 2 s | D0 MISO, D1 MOSI, D2 CLK, D3 CS, D4 TX | Bus de la flash y UART durante el Hello World |
| `RAM_1.sr` | 10 s | D0 CS, D1 MISO, D2 MOSI, D3 CLK | Bus de la RAM durante `ram_test.S` |
| `RAM_HOLA.sr` | 6 s | D0 CS, D1 MISO, D2 MOSI, D3 CLK | Bus de la RAM al escribir `hola` con el programa de mayúsculas |

Para decodificar, se agrega el decodificador SPI (modo 0, CS activo en bajo) y, en `FLASH_TX.sr`, el decodificador UART a 481 baudios sobre TX.
