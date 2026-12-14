# Periférico de memoria de doble puerto (perip_dpram.v + dpram.v)
#   make sim_per   simula el periférico → make ver_per
#   make clean
TOP = perip_dpram
# Carpeta de salidas (simulación, formas de onda, reportes). Otra: make OUT=/tmp/otra
OUT ?= /tmp/$(TOP)
include ../../../sim_common/salidas.mk
include ../../../sim_common/vista.mk

sim_per:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/perip_dpram.vvp perip_dpram_TB.v perip_dpram.v dpram.v
	cp init_dpram.ini $(OUT)/
	cd $(OUT) && vvp perip_dpram.vvp

ver_per: ; $(call GTKWAVE,$(OUT)/perip_dpram_TB.vcd,perip_dpram.gtkw)
clean:   ; rm -rf $(OUT)
.PHONY: sim_per ver_per clean
