# Multiplicador de 32 bits con máquina de estados (mult_32.v)
#   make sim           simula el multiplicador completo     → make ver
#   make sim_control   simula solo la máquina de estados    → make ver_control
#   make clean
TOP = mult_32
# Carpeta de salidas (simulación, formas de onda, reportes). Otra: make OUT=/tmp/otra
OUT ?= /tmp/$(TOP)
include ../../../sim_common/salidas.mk
include ../../../sim_common/vista.mk

SRC = mult_32.v rsr.v lsr.v acc.v control_mult.v comp.v

sim:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/mult_32.vvp mult_32_TB.v $(SRC)
	cd $(OUT) && vvp mult_32.vvp

sim_control:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/control.vvp control_mult_TB.v control_mult.v
	cd $(OUT) && vvp control.vvp

ver:         ; $(call GTKWAVE,$(OUT)/mult_32_TB.vcd,sim_mult.gtkw)
ver_control: ; $(call GTKWAVE,$(OUT)/control_TB.vcd,control_mult.gtkw)
clean:       ; rm -rf $(OUT)
.PHONY: sim sim_control ver ver_control clean
