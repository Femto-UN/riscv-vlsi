# Ejemplo mínimo de cocotb: contador de 8 bits

El primer ejemplo del [capítulo 4 de la guía](../../../docs/guide/04_cocotb.md#44-primer-ejemplo-un-contador): un contador en Verilog (`contador.v`) y tres pruebas en Python (`test_contador.py`).

```bash
cocotb          # activa el entorno de cocotb (guía, capítulo 1)
make            # corre las pruebas: TESTS=3 PASS=3 FAIL=0
make ver        # abre las ondas en GTKWave
make clean
```
