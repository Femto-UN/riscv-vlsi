# 4. Pruebas automáticas con cocotb

[cocotb](https://www.cocotb.org/) permite escribir el testbench en **Python** mientras el procesador sigue en Verilog: Python da las entradas, imita a los vecinos del chip (memorias, terminal) y revisa los resultados con `assert`. Al final cada prueba sale **PASS** o **FAIL**, sin tener que mirar las ondas una por una.

**Antes de empezar:** OSS CAD Suite y el entorno de cocotb instalados ([capítulo 1](01_instalacion.md)).

## 4.1 Cómo está armado el testbench

![Así se arma la simulación cocotb del femto_UN](img/cocotb_femto_UN_bus_unico.svg)

Son tres archivos en `design/vlsi/tinytapeout/`:

| Archivo | Papel |
|---|---|
| `test_tt_um_femto.py` | **Las pruebas.** Cada función `@cocotb.test` carga un programa, lo deja correr y revisa el resultado. |
| `femto_tb.py` | **Los modelos.** Ensamblador RV32I, flash SPI, RAM SPI (FM25V02), UART y lector del banco de registros. |
| `tt_um_femto_cocotb.v` | **La envoltura (wrapper).** Conecta los pines de Tiny Tapeout y saca señales internas (registros, RAM) para observarlas. No cambia el procesador. |

El RTL del procesador (`design/vlsi/femto_UN/src/`) no se modifica para las pruebas.

## 4.2 Correr las pruebas

```bash
cocotb                                   # activa el entorno de cocotb
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make cocotb
```

Al final aparece el resumen: `TESTS=10 PASS=10 FAIL=0 SKIP=0`. Si una prueba falla, cocotb muestra la línea del `assert` y el valor que recibió.

Para ver las formas de onda de todas las pruebas:

```bash
make ver_cocotb
```

## 4.3 Las diez pruebas

| # | Prueba | Qué verifica |
|---|---|---|
| 1 | `execute_lui_from_cocotb_spi_flash` | Arranque y primera instrucción leída de la flash |
| 2 | `test_hello_world` | Una letra por registro (x10–x31), la frase escrita en la RAM y enviada por la UART |
| 3 | `test_alu` | Operaciones aritméticas y lógicas |
| 4 | `test_saltos` | Saltos y ramificaciones |
| 5 | `test_cargas_flash` | Cargas de datos desde la flash |
| 6 | `test_ram` | Lectura y escritura en la RAM, incluida la última palabra (0x7FFC), con la secuencia WREN + WRITE |
| 7 | `test_uart_tx` | Transmisión por la UART |
| 8 | `test_uart_rx` | Recepción por la UART, almacenamiento en la RAM y retransmisión |
| 9 | `test_interrupcion` | Atención de la IRQ por flanco |
| 10 | `test_programa_fpga` | Ejecuta el programa de la prueba en FPGA y genera `build/cocotb/programa_fpga.bin` |

En todas las pruebas, unos vigilantes revisan además que los dos chip select (flash y RAM) nunca estén activos al mismo tiempo y que el CS quede en alto al menos `SPI_DIV` ciclos entre tramas.

## 4.4 Qué se ve en GTKWave

**Programa de la prueba en FPGA (10–14 ms):** la UART envía `femto_UN FPGA`, `Hello World` y `Esperando IRQ...`. Por el mismo bus, `spi_cs_flash_n` está activo continuamente para leer instrucciones y `spi_cs_ram_n` se activa cerca de los 12 ms, cuando el programa escribe y lee la frase en la RAM. Los dos CS nunca coinciden.

![Bus SPI y UART](img/gtkwave_bus_spi.png)

**Detalle de la transmisión por la UART:** `tx_data` muestra cada carácter de `femto_UN` y `TXD` la trama serial correspondiente.

![UART TX](img/gtkwave_uart_tx.png)

---

*En preparación:* el flujo de una prueba paso a paso (de `make cocotb` al PASS/FAIL), los conceptos de cocotb que usa el testbench y cómo escribir una prueba nueva.
