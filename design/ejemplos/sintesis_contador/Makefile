# Síntesis del contador de 8 bits de ../cocotb_contador (guía, capítulo 6)
#
#   make             síntesis genérica: compuertas y flip-flops de Yosys
#   make sky130      con las celdas de SkyWater 130 nm (la primera vez descarga la librería)
#   make clean
# Otro ancho:  make sky130 ANCHO=16
#
# Los netlists y reportes quedan en RAM: ver ../../vlsi/sim_common/salidas.mk

include ../../vlsi/sim_common/salidas.mk
include ../../vlsi/sim_common/sky130.mk

SRC = ../cocotb_contador/contador.v
TOP = contador
ANCHO ?= 8

.PHONY: generica sky130 clean

generica:
	@mkdir -p $(OUT)
	yosys -q -w "unsupported expression" -l $(OUT)/generica.log -p " \
		read_verilog $(SRC); \
		chparam -set ANCHO $(ANCHO) $(TOP); \
		synth -top $(TOP); \
		tee -o $(OUT)/generica.txt stat; \
		write_verilog -noattr $(OUT)/$(TOP)_generico.v"
	@sed -n '/Number of cells/,/^$$/p' $(OUT)/generica.txt
	@echo "Netlist: $(OUT)/$(TOP)_generico.v"

sky130: $(LIB)
	@mkdir -p $(OUT)
	yosys -q -w "unsupported expression" -l $(OUT)/sky130.log -p " \
		read_verilog $(SRC); \
		chparam -set ANCHO $(ANCHO) $(TOP); \
		synth -top $(TOP); \
		dfflibmap -liberty $(LIB); \
		abc -liberty $(LIB); \
		opt_clean; \
		tee -o $(OUT)/sky130.txt stat -liberty $(LIB); \
		write_verilog -noattr $(OUT)/$(TOP)_sky130.v"
	@sed -n '/Number of cells/,/Chip area/p' $(OUT)/sky130.txt
	@echo "Netlist: $(OUT)/$(TOP)_sky130.v"

clean:
	rm -rf $(OUT)
