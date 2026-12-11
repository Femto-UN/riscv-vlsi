"""Pruebas cocotb del contador (guía, capítulo 4).

    make          corre las pruebas
    make ver      abre las ondas en GTKWave
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge


async def arrancar(dut):
    """Reloj de 100 MHz en paralelo y reset durante 2 ciclos."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())   # 1 · reloj
    dut.en.value = 1
    dut.rst.value = 1                                          # 2 · estímulo
    await ClockCycles(dut.clk, 2)
    dut.rst.value = 0


@cocotb.test()
async def test_cuenta(dut):
    """Después del reset, en 5 ciclos el contador llega a 5."""
    await arrancar(dut)
    await ClockCycles(dut.clk, 5)
    await FallingEdge(dut.clk)                                 # leer lejos del flanco
    assert dut.count.value == 5, f"count = {int(dut.count.value)}, se esperaba 5"  # 3 · chequeo


@cocotb.test()
async def test_pausa(dut):
    """Con en = 0 el contador se queda quieto."""
    await arrancar(dut)
    await ClockCycles(dut.clk, 3)
    await FallingEdge(dut.clk)
    antes = int(dut.count.value)
    dut.en.value = 0
    await ClockCycles(dut.clk, 10)
    await FallingEdge(dut.clk)
    assert dut.count.value == antes, f"count cambió de {antes} a {int(dut.count.value)}"


@cocotb.test()
async def test_desborde(dut):
    """Después de 255 vuelve a 0 (8 bits)."""
    await arrancar(dut)
    await ClockCycles(dut.clk, 256)
    await FallingEdge(dut.clk)
    assert dut.count.value == 0, f"count = {int(dut.count.value)}, se esperaba 0"
