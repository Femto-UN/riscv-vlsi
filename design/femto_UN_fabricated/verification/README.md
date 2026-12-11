# Verificación del silicio femto_UN (RTL = commit f15fccd)

Suite cocotb + Icarus en 5 niveles (Unit, Integration, Functional, End-to-End, Acceptance) para
`femtorv32_quark.v`, `MappedSPIFlash.v`, `MappedSPIRAM.v` (+ UART y el SoC completo `tt_um_femto`).
**No modifica el RTL.** Informe completo: `Informe_Verificacion_femto_UN.pdf`.

## Requisitos
`iverilog`, `cocotb>=2.0` (`pip install cocotb`), opcional `riscv64-unknown-elf-gcc` para `firmware/`.
Las fuentes se leen de `../src`, el diseño fabricado. Se puede probar otra carpeta con `make all SRC=<ruta>`.

## Uso
```
make unit          # Quark (20) + SPI RAM (12) + SPI Flash (12) + UART (9)
make integration   # 13        make functional  # 15      make e2e  # 6      make acceptance  # 11
make hw            # co-simulación del chip con el emulador RTL silicon_spi_mem.v (5)
make report        # tabla por nivel (<OUT>/results/<perfil>/summary.json)
MEM_PROFILE=standard       make all   # memorias comerciales (por defecto)
MEM_PROFILE=silicon_aware  make all   # emulador de memoria (modelo Python)
make unit IVERILOG_BIN=~/iverilog12/bin   # usar otro Icarus en vez del del PATH
```
`sim_build/` y `results/` se generan en memoria RAM, en `OUT` (por defecto
`/tmp/riscv-vlsi/femto_UN_fabricated/verification`, o `/dev/shm/...` si `/tmp` no es tmpfs). Ver [`design/vlsi/sim_common/README.md`](../../vlsi/sim_common/README.md).

## Resultados (esta versión del silicio)
| Perfil de memoria | Pasan | Notas |
|---|---|---|
| standard (flash/RAM comerciales) | 32 / 98 | 0/45 a nivel SoC: la CPU no arranca (DEF-F1, DEF-F2, DEF-R1) |
| silicon_aware (emulador) | 74 / 98 | los 24 fallos son defectos intrínsecos (DEF-S2/S3, DEF-U1/U2, DEF-R1) |
| HW co-sim (emulador RTL) | 5 / 5 | incluye firmware C compilado con GCC |

Con las fuentes de `design/femto_UN_fabricated/src`, `make all` da **74 / 98** con el perfil standard, igual con Icarus Verilog 12 y 13 (medido en diciembre de 2026). De los 24 fallos, 21 corresponden a defectos documentados del silicio y 3 no tienen defecto asociado (lectura y escritura de palabras en la RAM SPI). El detalle sale con `make report`.

## Cómo hacer funcionar el RISC-V (resumen; detalle en el PDF, sección 6)
1. Sustituir flash+RAM por `hw/silicon_spi_mem.v` (FPGA/CPLD, **mismo reloj** que el chip).
2. Firmware: R1 `nop` en dirección 0 · R2 inicializar registros · R3 código/constantes en flash ·
   R4 RAM sólo `lw/sw` · R5 valores de 31 bits + máscara `& 0x7FFFFFFF` · R6 sin pila/recursión ·
   R7 UART: dato, `ctrl=8`, `ctrl=0`, esperar `tx_busy` · R8 reloj ≈24 MHz (115200 baud = f/208).
3. `cd firmware && make` → `hello.bin` (imagen de la flash en la dirección 0).

## Carpetas
`lib/` ensamblador RV32I, ISS, modelos SPI, banco SoC · `unit/ integration/ functional/ e2e/ acceptance/` pruebas ·
`hw/` emulador RTL + co-simulación · `firmware/` crt0, linker, ejemplo C · `tools/` catálogo de defectos e informe ·
`future/` propuesta de MappedSPIRAM corregido (NO aplicada al silicio).
