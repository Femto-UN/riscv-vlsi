# Ejemplo mínimo de cocotb: un contador de 8 bits (guía, capítulo 4)
#
#   make          compila contador.v y corre las pruebas de test_contador.py
#   make ver      abre las formas de onda en GTKWave
#   make clean    borra lo generado
#
# Antes: activar el entorno de cocotb (alias "cocotb" del capítulo 1).
# Las salidas quedan en RAM: ver ../../vlsi/sim_common/salidas.mk

include ../../vlsi/sim_common/salidas.mk

SIM                 ?= icarus
TOPLEVEL_LANG        = verilog
VERILOG_SOURCES      = $(CURDIR)/contador.v
COCOTB_TOPLEVEL      = contador
COCOTB_TEST_MODULES  = test_contador
SIM_BUILD            = $(OUT)
COCOTB_RESULTS_FILE  = $(OUT)/results.xml
WAVES                = 1

include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: ver
ver:
	gtkwave $(OUT)/contador.fst

clean::
	rm -rf $(OUT) __pycache__
