# Divisor de 16 bits con máquina de estados (div_16.v)
#   make sim           simula el divisor completo           → make ver
#   make sim_control   simula solo la máquina de estados    → make ver_control
#   make clean
TOP = div_16
# Carpeta de salidas (simulación, formas de onda, reportes). Otra: make OUT=/tmp/otra
OUT ?= /tmp/$(TOP)
include ../../../../sim_common/salidas.mk
include ../../../../sim_common/vista.mk

SRC = div_16.v control_div.v subtractor.v lsr_div.v counter_div.v final_result.v

sim:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/div_16.vvp div_16_TB.v $(SRC)
	cd $(OUT) && vvp div_16.vvp

sim_control:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/control.vvp control_div_TB.v control_div.v
	cd $(OUT) && vvp control.vvp

ver:         ; $(call GTKWAVE,$(OUT)/div_16_TB.vcd,div_16.gtkw)
ver_control: ; $(call GTKWAVE,$(OUT)/control_TB.vcd,control_div.gtkw)
clean:       ; rm -rf $(OUT)
.PHONY: sim sim_control ver ver_control clean
