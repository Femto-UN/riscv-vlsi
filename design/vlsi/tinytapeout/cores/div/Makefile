# Divisor (div.v) y su periférico (perip_div.v)
#   make sim       simula el bloque divisor        → make ver
#   make sim_per   simula el divisor como periférico → make ver_per
#   make clean
TOP = div
# Carpeta de salidas (simulación, formas de onda, reportes). Otra: make OUT=/tmp/otra
OUT ?= /tmp/$(TOP)
include ../../../sim_common/salidas.mk
include ../../../sim_common/vista.mk

sim:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/div.vvp div_TB.v div.v
	cd $(OUT) && vvp div.vvp

sim_per:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/perip_div.vvp perip_div_TB.v perip_div.v div.v
	cd $(OUT) && vvp perip_div.vvp

ver:     ; $(call GTKWAVE,$(OUT)/div_TB.vcd,div.gtkw)
ver_per: ; $(call GTKWAVE,$(OUT)/perip_div_TB.vcd,perip_div.gtkw)
clean:   ; rm -rf $(OUT)
.PHONY: sim sim_per ver ver_per clean
