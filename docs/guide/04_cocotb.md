# 4. Pruebas automáticas con cocotb

[cocotb](https://www.cocotb.org/) permite escribir el testbench en **Python** mientras el circuito sigue en Verilog: Python da las entradas, imita a los vecinos del chip (memorias, terminal) y revisa los resultados con `assert`. Al final cada prueba sale **PASS** o **FAIL**, sin mirar las ondas una por una. El nombre viene de *COroutine based COsimulation TestBench*.

**Antes de empezar:** OSS CAD Suite y cocotb listos ([capítulo 1](01_instalacion.md), sección 1.5) y el capítulo 2 leído: aquí se prueba el mismo procesador, pero desde Python.

## Contenido

1. [Por qué cocotb](#41-por-qué-cocotb)
2. [Cómo funciona](#42-cómo-funciona)
3. [Las piezas de una prueba](#43-las-piezas-de-una-prueba)
4. [Primer ejemplo: un contador](#44-primer-ejemplo-un-contador)
5. [El banco de pruebas del femto_UN](#45-el-banco-de-pruebas-del-femto_un)
6. [Correr las pruebas del procesador](#46-correr-las-pruebas-del-procesador)
7. [Ejercicio: escribir una prueba nueva](#47-ejercicio-escribir-una-prueba-nueva)
8. [Las ondas de cocotb](#48-las-ondas-de-cocotb)
9. [La suite del diseño fabricado](#49-la-suite-del-diseño-fabricado)
10. [Problemas frecuentes](#410-problemas-frecuentes)

---

## 4.1 Por qué cocotb

El testbench del capítulo 2 está en Verilog y funciona, pero tiene límites: los modelos de las memorias son cientos de líneas de Verilog de prueba, y para revisar casi cualquier cosa hay que abrir GTKWave. Con cocotb:

| Aspecto | Testbench en Verilog | cocotb |
|---|---|---|
| Modelos de los periféricos | Largos, en Verilog de prueba | Pocas líneas, como funciones de Python |
| Veredicto | Se mira en GTKWave | PASS / FAIL automático y `results.xml` |
| Reutilización | Se ajusta en cada versión | Las mismas pruebas sirven para el RTL y el netlist |
| Velocidad | Más rápido | Más lento: cada `await` cruza entre Python y el simulador |
| Aprendizaje | Ya conocido en el curso | Pide entender `async`/`await` |

cocotb no reemplaza al simulador (sigue siendo Icarus Verilog): reemplaza la parte tediosa de probar.

---

## 4.2 Cómo funciona

![Qué pasa al correr make cocotb](img/cocotb_flujo.svg)

Son tres piezas que trabajan por turnos:

1. **Las pruebas** (Python): deciden qué entradas dar al circuito y qué salidas esperar.
2. **cocotb** (el puente, por VPI, la interfaz de Verilog para programas externos): lleva los mensajes entre Python y el simulador. Nunca modifica el circuito.
3. **Icarus Verilog** (el simulador): hace funcionar el circuito ciclo a ciclo.

Cuando Python escribe `await RisingEdge(dut.clk)` se queda esperando; el simulador avanza hasta ese flanco y le devuelve el control. Python lee o escribe señales (`dut.rst.value = 0`) y vuelve a esperar. Así, varias tareas de Python (el reloj, los modelos de las memorias, un vigilante del bus) corren "al mismo tiempo" dentro de la misma simulación.

---

## 4.3 Las piezas de una prueba

Con estas ocho se escriben todas las pruebas del repositorio:

| Pieza | En palabras sencillas |
|---|---|
| `dut` | El circuito bajo prueba: se leen y escriben sus señales, como `dut.rst.value = 0` |
| `@cocotb.test()` | Marca una función como prueba; cocotb la encuentra y la ejecuta sola |
| `await` | "Espera aquí hasta que pase algo en el circuito" |
| `RisingEdge` / `FallingEdge` | Esperar a que una señal suba o baje (el reloj, un chip select) |
| `Timer(10, unit="us")` | Esperar un tiempo de simulación |
| `ClockCycles(dut.clk, n)` | Esperar `n` ciclos de reloj |
| `cocotb.start_soon()` | Poner a correr algo en paralelo: el reloj, un vigilante, una memoria imitada |
| `assert` | La pregunta del examen: si la respuesta no es la esperada, la prueba sale FAIL |

---

## 4.4 Primer ejemplo: un contador

Antes del procesador, un circuito de unas 15 líneas: [`design/ejemplos/cocotb_contador/`](../../design/ejemplos/cocotb_contador/).

**El circuito** (`contador.v`): cuenta en cada flanco de subida mientras `en = 1`; `rst = 1` lo pone en 0.

**Las pruebas** (`test_contador.py`). La primera, completa:

```python
@cocotb.test()
async def test_cuenta(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())   # 1 · reloj de 100 MHz en paralelo
    dut.en.value = 1
    dut.rst.value = 1                                          # 2 · estímulo: reset 2 ciclos
    await ClockCycles(dut.clk, 2)
    dut.rst.value = 0
    await ClockCycles(dut.clk, 5)                              #     y 5 ciclos contando
    await FallingEdge(dut.clk)                                 #     leer lejos del flanco
    assert dut.count.value == 5                                # 3 · chequeo
```

Las otras dos revisan que con `en = 0` la cuenta no cambie y que después de 255 vuelva a 0.

**El Makefile** solo dice qué compilar y qué pruebas correr; el resto lo pone cocotb:

```make
SIM                 ?= icarus
TOPLEVEL_LANG        = verilog
VERILOG_SOURCES      = $(CURDIR)/contador.v
COCOTB_TOPLEVEL      = contador            # módulo de Verilog que se prueba
COCOTB_TEST_MODULES  = test_contador       # archivo de Python con las pruebas
WAVES                = 1                   # guardar las ondas (contador.fst)
include $(shell cocotb-config --makefiles)/Makefile.sim
```

**Correrlo:**

```bash
cocotb                                      # activa el entorno (capítulo 1)
cd ~/riscv-vlsi/design/ejemplos/cocotb_contador
make
```

```text
** test_contador.test_cuenta      PASS
** test_contador.test_pausa       PASS
** test_contador.test_desborde    PASS
** TESTS=3 PASS=3 FAIL=0 SKIP=0
```

![Las tres pruebas del contador](img/cap04/01_contador.png)

`make ver` abre las ondas (`contador.fst`, el formato comprimido de GTKWave). **Para practicar:** cambiar el `5` del `assert` por `6`, correr `make` y leer el mensaje del FAIL.

---

## 4.5 El banco de pruebas del femto_UN

![Así se arma la simulación cocotb del femto_UN](img/cocotb_femto_UN_bus_unico.svg)

Son dos archivos en `design/vlsi/tinytapeout/`:

| Archivo | Papel |
|---|---|
| `tt_um_femto_cocotb.v` | **La envoltura.** Rodea al chip (`tt_um_femto`), le da nombres claros a los pines (`spi_sck`, `flash_cs_n`, `uart_tx`...) y deja ver señales internas. No cambia el procesador. |
| `test_tt_um_femto.py` | **Todo lo de Python:** el ensamblador, los modelos de los vecinos y las 10 pruebas. |

Dentro de `test_tt_um_femto.py`, de arriba hacia abajo:

| Parte | Qué hace |
|---|---|
| `R`, `I`, `LOAD`, `SW`, `BRANCH`, `LUI`, `LI`... | **Ensamblador RV32I en Python:** cada función devuelve el número de 32 bits de una instrucción. Así cada prueba escribe su propio programa sin compilar nada. |
| `Programa` | Junta instrucciones (`p.add(...)`), sabe enviar y recibir por la UART (`p.putc`, `p.getc`) y arma la imagen de la flash. |
| `SpiFlash` | Imita la flash: atiende el comando `03h` y entrega los bytes del programa. |
| `SpiRam` | Imita la RAM FM25V02: comandos `06h` (WREN), `02h` (WRITE) y `03h` (READ); se queja si se escribe sin WREN. |
| `un_solo_cs` | **Vigilante:** en todas las pruebas revisa que la flash y la RAM nunca estén seleccionadas a la vez y que el CS quede en alto entre tramas. |
| `Uart` | La terminal: lee lo que sale por `uart_tx` y puede enviar texto por `uart_rx`. |
| `Chip`, `start()` | Arranca todo: reloj de 24 MHz, los modelos y el vigilante con `start_soon`, y suelta el reset. `run_until(dirección)` deja correr el procesador hasta esa instrucción; `check({registro: valor})` compara registros. |

**Una prueba completa** (`test_hello_world`, resumida):

```python
@cocotb.test()
async def test_hello_world(dut):
    p = Programa()                                   # 1 · el programa, en Python
    p.add(LI(8, UART), LI(1, RAM))
    for reg, letra in zip(REGISTROS_FRASE, FRASE):   #     una letra por registro
        p.add(I("addi", reg, 0, letra))
    ...                                              #     la frase en la RAM y por la UART
    fin = p.fin()
    chip = await start(dut, p)                       # 2 · reloj, modelos, reset
    await chip.run_until(fin, max_cycles=3_000_000)  # 3 · dejarlo correr
    chip.check(dict(zip(REGISTROS_FRASE, FRASE)))    # 4 · revisar los registros,
    assert bytes(chip.ram.mem[:11]) == FRASE         #     la RAM
    assert chip.uart.received == FRASE               #     y lo que salió por la UART
```

---

## 4.6 Correr las pruebas del procesador

```bash
cocotb
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make cocotb
```

Tarda cerca de un minuto y medio. Al final:

![Resultado de make cocotb](img/cap01/08_make_cocotb.png)

| # | Prueba | Qué verifica |
|---|---|---|
| 1 | `execute_lui_from_cocotb_spi_flash` | Arranque: lee la flash (comando `03h`, direcciones 0 y 4) y ejecuta `lui x6` |
| 2 | `test_hello_world` | Una letra por registro (x10 a x31), la frase en la RAM y por la UART |
| 3 | `test_alu` | Operaciones aritméticas y lógicas contra el valor calculado en Python |
| 4 | `test_saltos` | Saltos condicionales tomados y no tomados, `jal` y `jalr` |
| 5 | `test_cargas_flash` | `lw`, `lh`, `lhu`, `lb` y `lbu` de constantes guardadas en la flash |
| 6 | `test_ram` | Escritura con WREN + WRITE y lectura, incluida la última palabra (`0x7FFC`) |
| 7 | `test_uart_tx` | El texto que envía el procesador llega completo a la terminal |
| 8 | `test_uart_rx` | Recibe texto, lo guarda en la RAM y lo devuelve |
| 9 | `test_interrupcion` | Un pulso en IRQ hace saltar a la rutina y volver con `mret` |
| 10 | `test_programa_fpga` | El programa de la prueba en la FPGA; deja `build/cocotb/programa_fpga.bin` ([capítulo 7](07_fpga.md)) |

**Una sola prueba:** `make cocotb COCOTB_TEST_FILTER=test_alu`. El nombre es una expresión regular: `COCOTB_TEST_FILTER="test_uart"` corre las dos de la UART.

**El reporte:** además de la tabla, cocotb deja `results.xml` (formato JUnit, el que leen los servidores de integración continua) en la carpeta de salidas: `/tmp/riscv-vlsi/vlsi/tinytapeout/cocotb/` o `/dev/shm/...`.

---

## 4.7 Ejercicio: escribir una prueba nueva

Una prueba que sume `20 + 22` en el procesador y guarde el resultado en la RAM. Se agrega al final de `test_tt_um_femto.py` desde la terminal, copiando y pegando este bloque completo (`cat >> archivo <<'EOF' ... EOF` agrega lo que está entre las dos marcas, con los espacios exactos; en Python los espacios del inicio de cada línea importan):

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
cat >> test_tt_um_femto.py <<'EOF'


@cocotb.test()
async def test_mi_prueba(dut):
    """Suma 20 + 22 en x6 y guarda el resultado en la primera palabra de la RAM."""
    p = Programa()
    p.add(I("addi", 5, 0, 20))          # x5 = 20
    p.add(I("addi", 6, 5, 22))          # x6 = x5 + 22
    p.add(LI(1, RAM), SW(6, 1, 0))      # RAM[0] = x6
    fin = p.fin()
    chip = await start(dut, p)
    await chip.run_until(fin)
    chip.check({5: 20, 6: 43})          # error a propósito: debería ser 42
    assert chip.ram.mem[0] == 42, f"RAM[0] = {chip.ram.mem[0]}"
EOF
```

**1. Correrla con el error:**

```bash
make cocotb COCOTB_TEST_FILTER=test_mi_prueba
```

```text
AssertionError: registros incorrectos: x6 = 42 (se esperaba 43)
...
** test_tt_um_femto.test_mi_prueba   FAIL
** TESTS=1 PASS=0 FAIL=1 SKIP=0
make: *** [Makefile:58: cocotb] Error 2
```

![La prueba falla y dice por qué](img/cap04/02_mi_prueba_fail.png)

cocotb muestra qué registro tenía qué valor: no hace falta abrir las ondas para saber qué pasó. El `Error 2` del final es de `make`, que avisa que alguna prueba falló.

**2. Corregir** el `43` por `42` y correr otra vez:

```bash
sed -i 's/6: 43})          # error a propósito: debería ser 42/6: 42})/' test_tt_um_femto.py
make cocotb COCOTB_TEST_FILTER=test_mi_prueba
```


```text
** test_tt_um_femto.test_mi_prueba   PASS
** TESTS=1 PASS=1 FAIL=0 SKIP=0
```

![La prueba pasa](img/cap04/03_mi_prueba_pass.png)

**3. Volver al original:** `git checkout -- design/vlsi/tinytapeout/test_tt_um_femto.py`.

---

## 4.8 Las ondas de cocotb

La envoltura guarda las ondas de todas las pruebas en un solo VCD, una después de otra:

```bash
make ver_cocotb
```

La vista `tt_um_femto_cocotb.gtkw` trae el bus SPI, la UART, los registros y la RAM. Con `DESDE` y `HASTA` se abre en el tramo de una prueba ([capítulo 3](03_gtkwave.md#32-moverse-por-el-tiempo)).

**Programa de la prueba en FPGA (10 a 14 ms):** la UART envía `femto_UN FPGA`, `Hello World` y `Esperando IRQ...`. Por el mismo bus, `flash_cs_n` se activa continuamente para leer instrucciones y `ram_cs_n` cerca de los 12 ms, cuando el programa escribe y lee la frase en la RAM. Los dos nunca coinciden: es lo que revisa el vigilante `un_solo_cs`.

![Bus SPI y UART](img/gtkwave_bus_spi.png)

**Detalle de la UART:** `tx_data` muestra cada carácter de `femto_UN` y `TXD` su trama serial.

![UART TX](img/gtkwave_uart_tx.png)

---

## 4.9 La suite del diseño fabricado

[`design/femto_UN_fabricated/verification/`](../../design/femto_UN_fabricated/verification/) tiene 98 pruebas cocotb del femto_UN **tal como se fabricó** (con dos buses SPI), en cinco niveles: unidad (cada módulo solo), integración, funcional, de punta a punta (los pines del chip) y de aceptación (los requisitos).

```bash
cocotb
cd ~/riscv-vlsi/design/femto_UN_fabricated/verification
make all          # tarda unos 6 minutos
```

El resultado esperado es **74 de 98**. Los fallos no son errores de las pruebas: 21 corresponden a defectos del silicio que la suite documenta (`tools/defects.py`) y 3 no tienen defecto asociado. `make report` los muestra agrupados. Es un ejemplo real de para qué sirve cocotb: las pruebas encuentran y dejan escritos los errores del diseño antes (o después) de fabricarlo.

---

## 4.10 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `cocotb-config: command not found` o `make: *** No rule to make target 'Makefile.sim'` | El entorno de cocotb no está activo: escribir `cocotb` (o `source ~/oss-cad-suite/environment`). |
| `Failed to import encodings module` | cocotb se instaló en un `venv` del sistema y choca con el `vvp` del OSS CAD Suite: usar el cocotb del OSS CAD (capítulo 1, sección 1.5). |
| `ModuleNotFoundError: No module named 'test_...'` | `COCOTB_TEST_MODULES` no coincide con el nombre del archivo `.py` (sin la extensión), o se corrió `make` en otra carpeta. |
| `No tests left after filtering with: ...` | Ninguna prueba se llama así: el nombre de `COCOTB_TEST_FILTER` está mal escrito o la prueba no quedó en el archivo (`grep -n "nombre" test_tt_um_femto.py`). |
| `IndentationError` | Los espacios del inicio de las líneas no coinciden: `@cocotb.test()` y `async def` van pegados al borde izquierdo y el cuerpo con 4 espacios. |
| `AttributeError: ... has no attribute 'xxx'` | La señal no existe con ese nombre en el módulo de Verilog: revisar `dut.<nombre>` contra los puertos. |
| La prueba se queda corriendo mucho tiempo | Un `await` espera algo que nunca pasa. `run_until` tiene un máximo de ciclos y termina con `el PC no llegó a ...`; en pruebas propias, usar `ClockCycles` o `Timer` con límite. |
| `Using PLUSARGS is deprecated` | Aviso de cocotb 2.x; no afecta el resultado. |
| `VCD warning: array word ... will conflict with an escaped identifier` | Aviso de Icarus por guardar memorias en el VCD; no afecta el resultado. |
