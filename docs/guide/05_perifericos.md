# 5. Periféricos

El procesador se comunica con el mundo por **periféricos**: bloques de hardware que el programa lee y escribe como si fueran memoria. Antes de conectar uno al procesador se prueba solo, con su propio testbench. Este capítulo recorre los periféricos del curso (multiplicador, divisores, memoria de doble puerto y controlador de flash): qué hacen, cómo están construidos y cómo se simulan.

**Antes de empezar:** capítulos 2 y 3 (simulación y GTKWave). La teoría de máquinas de estados y caminos de datos está en el [libro](../book/README.md).

## Contenido

1. [Qué es un periférico](#51-qué-es-un-periférico)
2. [Correr todas las simulaciones](#52-correr-todas-las-simulaciones)
3. [El multiplicador por dentro](#53-el-multiplicador-por-dentro)
4. [El multiplicador como periférico](#54-el-multiplicador-como-periférico)
5. [Camino de datos y control por separado (`mult_ASM`)](#55-camino-de-datos-y-control-por-separado-mult_asm)
6. [Los divisores](#56-los-divisores)
7. [Memoria de doble puerto](#57-memoria-de-doble-puerto)
8. [Controlador de la flash SPI: una simulación que encuentra un error](#58-controlador-de-la-flash-spi-una-simulación-que-encuentra-un-error)
9. [Ejercicio: otra multiplicación](#59-ejercicio-otra-multiplicación)
10. [Problemas frecuentes](#510-problemas-frecuentes)

---

## 5.1 Qué es un periférico

El procesador solo sabe leer y escribir direcciones de memoria (`lw` y `sw`). Un periférico aprovecha eso: tiene unos **registros** en ciertas direcciones, y escribir o leer esas direcciones es darle órdenes o pedirle resultados. Todos los periféricos de esta carpeta tienen las mismas tres partes:

| Parte | Qué hace |
|---|---|
| **Decodificador de direcciones** | Con `cs` (chip select) activo, mira `addr` y decide a qué registro va la operación |
| **Registros de escritura** | Guardan lo que escribe el procesador: los operandos y la orden de empezar (`init`) |
| **Multiplexor de lectura** | Pone en `d_out` lo que el procesador pide: el resultado o el aviso de que terminó (`done`) |

**En el femto_UN** el decodificador general está en [`femto.v`](../../design/vlsi/femto_UN/src/femto.v) y usa los 16 bits altos de la dirección:

| Dirección | Periférico | Estado en el femto_UN |
|---|---|---|
| `0x0000_0000` | Flash SPI (programa) | Conectado |
| `0x0001_0000` | RAM SPI | Conectado |
| `0x0040_0000` | UART | Conectado |
| `0x0041_0000` | GPIO | Reservado (comentado en `femto.v`) |
| `0x0042_0000` | Multiplicador | Reservado (comentado en `femto.v`) |
| `0x0043_0000` | Divisor | Reservado (comentado en `femto.v`) |
| `0x0044_0000` | Binario a BCD | Reservado (comentado en `femto.v`) |

El chip fabricado solo lleva la UART y las memorias. Los periféricos de este capítulo se prueban por separado y están listos para conectarse en esas direcciones.

---

## 5.2 Correr todas las simulaciones

Los periféricos están en [`design/vlsi/tinytapeout/cores/`](../../design/vlsi/tinytapeout/cores/). Un solo comando corre todos y muestra el resultado de cada uno:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout/cores
make
```

```text
mult                 sim          OK: 0x55 x 0x33 = 0x000010ef
mult                 sim_per      OK: el periférico leyó 5 x 15 = 75
div                  sim          OK: 0xC86C / 0xCA = 0x000000fe
div                  sim_per      OK: el periférico leyó 240 / 15 = 16
mult_ASM             sim          OK: 0xF7 x 0x7F = 0x00007a89
mult_ASM             sim_control  OK: la FSM llegó a END (done = 1)
divider_ASM/div_16   sim          OK: 0x95EC / 0xCA = 0x00be
divider_ASM/div_16   sim_control  OK: la FSM llegó a END1 (DONE = 1)
divider_ASM          sim_per      OK: el periférico leyó 10 / 4 = 2
dpRAM                sim_per      OK: el puerto B leyó 3333
spi_flash            sim          lectura 1: la flash recibió el comando 0x01 (se esperaba 0x03); rdata = 0xffffff00
```

![Todas las simulaciones de los periféricos](img/cap05/01_todas.png)

Cada testbench revisa su propio resultado y dice `OK` o `ERROR`, como el del procesador en el capítulo 2. La última línea no es un `OK`: es un error real que la simulación encuentra (sección 5.8).

Cada carpeta se puede simular por separado y tiene sus vistas de GTKWave:

| Carpeta | Qué es | Simular | Ver |
|---|---|---|---|
| `mult/` | Multiplicador de 16 bits | `make sim` · `make sim_per` (periférico) | `make ver` · `make ver_per` |
| `div/` | Divisor de 16 bits | `make sim` · `make sim_per` | `make ver` · `make ver_per` |
| `mult_ASM/` | Multiplicador hecho con bloques (camino de datos + control) | `make sim` · `make sim_control` | `make ver` · `make ver_control` |
| `divider_ASM/div_16/` | Divisor hecho con bloques | `make sim` · `make sim_control` | `make ver` · `make ver_control` |
| `divider_ASM/` | El divisor anterior como periférico | `make sim_per` | `make ver_per` |
| `dpRAM/` | Memoria de doble puerto | `make sim_per` | `make ver_per` |
| `spi_flash/` | Controlador de flash SPI del femtoRV original | `make sim` | `make ver` |

Los `make ver...` aceptan `DESDE`, `HASTA` y `MARCA` como en el [capítulo 3](03_gtkwave.md#32-moverse-por-el-tiempo).

---

## 5.3 El multiplicador por dentro

[`mult/mult.v`](../../design/vlsi/tinytapeout/cores/mult/mult.v) multiplica dos números de 16 bits con el método de **sumar y desplazar**, el mismo que se usa a mano en binario: por cada bit de `B` en 1 se suma `A` al resultado, y en cada paso `A` se corre a la izquierda (se duplica) y `B` a la derecha.

Es una **máquina de estados**:

| Estado | Número | Qué hace |
|---|---|---|
| `START` | 0 | Espera `init = 1` |
| `START1` | 5 | Copia los operandos en `A` y `B` y pone el resultado en 0 |
| `CHECK` | 1 | Si el bit 0 de `B` es 1, va a `ADD`; si no, a `SHIFT` |
| `ADD` | 3 | `result = result + A` |
| `SHIFT` | 2 | `A = A << 1`, `B = B >> 1`; si `B` llegó a 0, va a `END` |
| `END` | 4 | `done = 1` durante 30 ciclos y vuelve a `START` |

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout/cores/mult
make sim
make ver
```

![El multiplicador calculando 85 x 51](img/cap05/02_mult.png)

La vista muestra los números en decimal. Con `A = 85` (`0x55`) y `B = 51` (`0x33` = `110011` en binario):

| Bit de B | ¿Suma? | `result` | `A` después | `B` después |
|---|---|---|---|---|
| 1 | sí | 0 + 85 = **85** | 170 | 25 |
| 1 | sí | 85 + 170 = **255** | 340 | 12 |
| 0 | no | 255 | 680 | 6 |
| 0 | no | 255 | 1360 | 3 |
| 1 | sí | 255 + 1360 = **1615** | 2720 | 1 |
| 1 | sí | 1615 + 2720 = **4335** | 5440 | 0 → `END` |

Son los valores que se ven en `result`, `A` y `B` en las ondas, y `state` recorre `5 1 3 2 1 3 2 1 2 1 2 1 3 2 1 3 2 4`. El resultado, `4335 = 0x10EF`, es el que revisa el testbench.

---

## 5.4 El multiplicador como periférico

[`mult/perip_mult.v`](../../design/vlsi/tinytapeout/cores/mult/perip_mult.v) envuelve al multiplicador con las tres partes de la sección 5.1. Sus registros:

| Dirección | Registro | Lectura o escritura |
|---|---|---|
| `0x04` | `A` (operando) | escritura |
| `0x08` | `B` (operando) | escritura |
| `0x0C` | `init` (empezar) | escritura |
| `0x10` | resultado | lectura |
| `0x14` | `done` (terminó) | lectura |

El testbench hace lo que haría un programa del procesador: escribe `A = 5`, `B = 15` y `init = 1`, espera, lee `done` y luego el resultado.

```bash
make sim_per
make ver_per
```

![El periférico multiplicador visto desde el bus](img/cap05/03_perip_mult.png)

En las ondas se ve cada acceso como una ventana de `cs` en 1: tres escrituras (`wr = 1`, direcciones `04`, `08`, `0C`) y dos lecturas (`rd = 1`, direcciones `14` y `10`). El decodificador traduce cada dirección en un bit de `s`, y en la última lectura `d_out` muestra `0000004B` = 75.

En el procesador, la misma secuencia serían cinco instrucciones (con el periférico en `0x0042_0000` y su dirección en `t0`):

```asm
li   t1, 5
sw   t1, 0x04(t0)       # A = 5
li   t1, 15
sw   t1, 0x08(t0)       # B = 15
li   t1, 1
sw   t1, 0x0C(t0)       # init = 1
espera:
lw   t1, 0x14(t0)       # done
beqz t1, espera
lw   a0, 0x10(t0)       # a0 = 75
```

---

## 5.5 Camino de datos y control por separado (`mult_ASM`)

[`mult_ASM/`](../../design/vlsi/tinytapeout/cores/mult_ASM/) hace la misma multiplicación, pero separada en bloques, como se diseña con una **carta ASM** (*Algorithmic State Machine*):

| Archivo | Bloque | Papel |
|---|---|---|
| `lsr.v` | Registro de desplazamiento a la izquierda | Guarda `A` y lo duplica |
| `rsr.v` | Registro de desplazamiento a la derecha | Guarda `B` y lo divide entre 2 |
| `acc.v` | Acumulador | Suma `A` al resultado parcial |
| `comp.v` | Comparador | Avisa cuando `B` llegó a 0 |
| `control_mult.v` | Unidad de control | La máquina de estados: da las órdenes `add`, `sh` y `done` |
| `mult_32.v` | El multiplicador | Conecta los bloques |

El **camino de datos** (registros, sumador, comparador) hace las operaciones; la **unidad de control** decide cuándo. Así cada parte se prueba por separado:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout/cores/mult_ASM
make sim_control    # solo la máquina de estados: imprime cada estado y sus salidas
make sim            # el multiplicador completo: 0xF7 x 0x7F = 0x7A89
```

`make sim_control` imprime una línea por ciclo con el estado y las órdenes (`add`, `sh`, `done`). Con esa tabla se puede comparar contra la carta ASM del diseño, estado por estado.

---

## 5.6 Los divisores

Dividir es el proceso contrario: **restar y desplazar**. En cada paso se corre el dividendo a la izquierda y se intenta restar el divisor; si la resta no da negativo, ese bit del cociente es 1 y el resto se queda con el resultado de la resta.

| Carpeta | Qué es | Prueba |
|---|---|---|
| `div/` | Divisor en una sola máquina de estados, como `mult` | `0xC86C / 0xCA = 0xFE` (51 308 / 202 = 254) |
| `div/` (`sim_per`) | Como periférico, con los mismos registros que `perip_mult` | 240 / 15 = 16 |
| `divider_ASM/div_16/` | Divisor con bloques: `lsr_div`, `subtractor`, `counter_div`, `control_div` y `final_result` | `0x95EC / 0xCA = 0xBE` (38 380 / 202 = 190) |
| `divider_ASM/` | `div_16` como periférico | 10 / 4 = 2 |

**Un detalle que muestran los testbench de los periféricos divisores:** el divisor deja `done` en 1 solo unos ciclos y luego vuelve a empezar, así que no sirve esperar un tiempo fijo y leer. Los testbench preguntan por `done` una y otra vez (`while (d_out[0] !== 1) ...`) hasta que vale 1, y en ese momento leen el resultado. Es lo mismo que hace el bucle `espera:` del programa de la sección 5.4.

El periférico de `divider_ASM/` usa otras direcciones: `0x0` A, `0x2` B, `0x4` init, `0x6` done y `0x8` cociente.

---

## 5.7 Memoria de doble puerto

[`dpRAM/`](../../design/vlsi/tinytapeout/cores/dpRAM/) es una memoria con **dos puertos**: por el puerto A escribe el procesador y por el puerto B lee otro circuito (por ejemplo, un controlador de pantalla), al mismo tiempo y sin estorbarse. La prueba escribe `1111`, `2222` y `3333` por el puerto A y comprueba que el puerto B lee la última:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout/cores/dpRAM
make sim_per        # OK: el puerto B leyó 3333
```

Al compilar aparece un `warning` porque se conecta una señal de 32 bits a un puerto de 13, y otro porque `init_dpram.ini` tiene menos datos que la memoria; los dos son esperados y no afectan la prueba.

---

## 5.8 Controlador de la flash SPI: una simulación que encuentra un error

[`spi_flash/`](../../design/vlsi/tinytapeout/cores/spi_flash/) prueba `MappedSPIFlash.v`, el controlador de flash del femtoRV original (una versión anterior a la del chip fabricado, que está en `design/femto_UN_fabricated/src/`). El testbench le pide leer las primeras palabras de `firmware_flash.hex` con el mismo modelo de flash del capítulo 2, y muestra qué recibió la flash:

```text
lectura 1: la flash recibió el comando 0x01 (se esperaba 0x03); rdata = 0xffffff00
lectura 2: la flash recibió el comando 0x01 (se esperaba 0x03); rdata = 0xffffff04
```

La flash debía recibir `03` (`0000 0011`, leer) y recibe `01` (`0000 0001`): los bits del comando llegan **corridos un lugar**, la flash no entiende la orden y el dato leído no es el del programa (debía ser `0x00000013`, la instrucción `nop`). Con `make ver` se ve en las ondas: hay que comparar los flancos de subida de `CLK` (cuando la flash toma cada bit) con los cambios de `MOSI` al comienzo de la trama, justo después de que baja `CS_N`.

Este es el tipo de error que una simulación debe encontrar antes de fabricar. Los defectos parecidos que sí llegaron al chip están documentados en la suite del diseño fabricado (capítulo 4, sección 4.9: `DEF-F1` y `DEF-F2` en `tools/defects.py`), y el femto_UN actual ya no usa este controlador: lo reemplazó `MappedSPIBus.v`, que lee bien la flash en la simulación del capítulo 2.

---

## 5.9 Ejercicio: otra multiplicación

Cambiar los operandos del testbench del multiplicador por `7 x 6`:

1. En `mult/mult_TB.v`, en la línea `clk = 0; reset = 0; init = 0; op_A = 16'h0055; op_B = 16'h0033;`, poner `op_A = 16'h0007; op_B = 16'h0006;`.
2. `make sim`: el testbench dice `ERROR: 0x55 x 0x33 dio 0x0000002a, se esperaba 0x10ef`, porque la revisión automática todavía espera el resultado anterior. `0x2A` = 42 es lo correcto.
3. Al final del archivo, cambiar `32'h10ef` por `32'h2a` (y los textos `0x55 x 0x33` por `0x7 x 0x6`) y volver a correr: `OK: 0x7 x 0x6 = 0x0000002a`.
4. `make ver`: con `B = 6` (`110`) el multiplicador solo suma dos veces. Contar cuántas veces pasa por el estado 3 (`ADD`).
5. Volver al original: `git checkout -- mult/mult_TB.v`.

Se puede hacer con `nano mult/mult_TB.v`, o con `sed` (cambia un texto por otro dentro del archivo):

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout/cores/mult
sed -i "s/op_A = 16'h0055; op_B = 16'h0033;/op_A = 16'h0007; op_B = 16'h0006;/" mult_TB.v
make sim 2>&1 | grep -E "OK|ERROR"
sed -i "s/32'h10ef/32'h2a/; s/0x55 x 0x33/0x7 x 0x6/g; s/se esperaba 0x10ef/se esperaba 0x2a/" mult_TB.v
make sim 2>&1 | grep -E "OK|ERROR"
git checkout -- mult_TB.v
```

---

## 5.10 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `make` en `cores/` muestra `(sin resultado: revisar con make -C ...)` | Esa simulación no imprimió `OK` ni `ERROR`: correrla sola con el comando que se indica para ver el error de compilación. |
| `ERROR: ... se esperaba ...` después de cambiar los operandos | Es lo esperado: actualizar también el valor de la revisión automática al final del testbench. |
| `warning: Port ... expects 13 bit(s), given 32` (dpRAM) | Aviso esperado: el puerto de dirección es de 13 bits y se le conectan los bits bajos. |
| `$readmemh(init_dpram.ini): Not enough words in the file` | Aviso esperado: el archivo de inicio solo llena las primeras posiciones de la memoria. |
| GTKWave dice que no encuentra el `.vcd` | Simular primero (`make sim`, `make sim_per`...) en la misma carpeta: los VCD quedan en `/tmp/<bloque>` (variable `OUT` del Makefile) y se borran con `make clean`. |
