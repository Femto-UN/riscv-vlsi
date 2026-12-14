# Periférico divisor (peripheral_div.v) con el divisor de 16 bits de div_16/
#   make sim_per   simula el periférico → make ver_per
#   make clean
TOP = peripheral_div
# Carpeta de salidas (simulación, formas de onda, reportes). Otra: make OUT=/tmp/otra
OUT ?= /tmp/$(TOP)
include ../../../sim_common/salidas.mk
include ../../../sim_common/vista.mk

SRC = peripheral_div.v div_16/div_16.v div_16/control_div.v div_16/counter_div.v \
      div_16/final_result.v div_16/lsr_div.v div_16/subtractor.v

sim_per:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/peripheral_div.vvp peripheral_div_TB.v $(SRC)
	cd $(OUT) && vvp peripheral_div.vvp

ver_per: ; $(call GTKWAVE,$(OUT)/peripheral_div_TB.vcd,per_div_sim.gtkw)
clean:   ; rm -rf $(OUT)
.PHONY: sim_per ver_per clean
