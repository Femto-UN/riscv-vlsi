# Multiplicador (mult.v) y su periférico (perip_mult.v)
#   make sim       simula el bloque multiplicador          → make ver
#   make sim_per   simula el multiplicador como periférico → make ver_per
#   make clean
TOP = mult
# Carpeta de salidas (simulación, formas de onda, reportes). Otra: make OUT=/tmp/otra
OUT ?= /tmp/$(TOP)
include ../../../sim_common/salidas.mk
include ../../../sim_common/vista.mk

sim:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/mult.vvp mult_TB.v mult.v
	cd $(OUT) && vvp mult.vvp

sim_per:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/perip_mult.vvp perip_mult_TB.v perip_mult.v mult.v
	cd $(OUT) && vvp perip_mult.vvp

ver:     ; $(call GTKWAVE,$(OUT)/mult_TB.vcd,mult.gtkw)
ver_per: ; $(call GTKWAVE,$(OUT)/perip_mult_TB.vcd,perip_mult.gtkw)
clean:   ; rm -rf $(OUT)
.PHONY: sim sim_per ver ver_per clean
