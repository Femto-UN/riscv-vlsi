# Simulación del femto_UN (bus SPI único e interrupciones)
#
#   make sim          testbench en Verilog: Hello World por la UART      → make ver
#   make cocotb       10 pruebas automáticas con cocotb                   → make ver_cocotb
#   make sintesis     síntesis con Yosys y las celdas de SkyWater 130 nm
#   make sim_post     simula el netlist sintetizado con el mismo testbench → make ver_post
#   make tt_um_femto  simula el netlist post-layout del chip fabricado     → make ver_gl
#   make svg          dibuja el circuito con netlistsvg
#   make clean        borra lo generado
#
# Las salidas (ejecutables, VCD, netlist) quedan en RAM: ver ../sim_common/salidas.mk
# Cada "make ver..." abre GTKWave con las señales ya puestas (archivos .gtkw).
# Con DESDE, HASTA y MARCA abre en un intervalo: make ver DESDE=93us HASTA=105us

TOP = tt_um_femto

# RTL del procesador
SRC = ../femto_UN/src
OBJS  = $(SRC)/femto.v
OBJS += $(SRC)/femtorv32_quark_un_irq.v
OBJS += $(SRC)/MappedSPIBus.v
OBJS += $(SRC)/perip_uart.v
OBJS += $(SRC)/uart.v

# Modelos del testbench: flash, RAM FM25V02 y límite de ciclos
SIM_OBJS  = cores/sim_spi_flash/spiflash.v
SIM_OBJS += cores/sim_spi_ram/spiram.v
SIM_OBJS += ../sim_common/tb_limite.v

# Modelos de las celdas de sky130 (simulación de netlists)
SKY_OBJS = verilog_model/sky130_fd_sc_hd.v verilog_model/primitives.v

# PDK de SkyWater 130 nm: por defecto el que instala create_SDK_TinyTapeOut.sh
# (capítulo 1 de la guía). Otra ruta:  make sintesis PDK_ROOT=...
PDK_ROOT ?= $(HOME)/ttsky25b-sdk/docker/pdk
PDK      ?= sky130A
LIB      ?= $(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

include ../sim_common/salidas.mk

.PHONY: sim cocotb sintesis sim_post tt_um_femto svg ver ver_cocotb ver_post ver_gl clean

# ---------------------------------------------------------------- RTL
sim:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/sim.vvp -DBENCH -DSIM -DPASSTHROUGH_PLL -DBOARD_FREQ=27 -DCPU_FREQ=27 \
		$(TOP)_TB.v $(OBJS) $(SIM_OBJS)
	vvp $(OUT)/sim.vvp +vcd=$(OUT)/$(TOP)_TB.vcd
	@echo "Formas de onda: $(OUT)/$(TOP)_TB.vcd   (make ver)"

# ---------------------------------------------------------------- cocotb
# Se evalúa solo al correr 'make cocotb' (así no avisa si el venv de cocotb no está activo)
COCOTB_MAKEFILES = $(shell cocotb-config --makefiles 2>/dev/null)
COCOTB_SOURCES := $(abspath $(TOP)_cocotb.v $(OBJS))

cocotb:
	@mkdir -p build/cocotb   # aquí queda programa_fpga.bin (lo usa femto_UN/fpga)
	$(MAKE) -f $(COCOTB_MAKEFILES)/Makefile.sim \
		SIM=icarus \
		TOPLEVEL_LANG=verilog \
		VERILOG_SOURCES="$(COCOTB_SOURCES)" \
		COMPILE_ARGS="-DBENCH" \
		TOPLEVEL=$(TOP)_cocotb \
		COCOTB_TEST_MODULES=test_$(TOP) \
		COCOTB_RESULTS_FILE=$(OUT)/cocotb/results.xml \
		SIM_BUILD=$(OUT)/cocotb \
		PLUSARGS="+vcd=$(OUT)/cocotb/$(TOP)_cocotb.vcd"

# ---------------------------------------------------------------- síntesis
$(LIB):
	@echo "No se encontró la librería de celdas: $(LIB)"
	@echo "Instale el PDK (guía, sección 1.8) o indique la ruta: make $(MAKECMDGOALS) PDK_ROOT=<ruta>"
	@false

sintesis: $(LIB)
	@mkdir -p $(OUT)
	yosys -q -l $(OUT)/sintesis.log -p " \
		read_verilog $(OBJS); \
		hierarchy -check -top $(TOP); \
		synth -top $(TOP) -flatten; \
		dfflibmap -liberty $(LIB); \
		abc -liberty $(LIB); \
		setundef -zero; \
		hilomap -singleton -hicell sky130_fd_sc_hd__conb_1 HI -locell sky130_fd_sc_hd__conb_1 LO; \
		splitnets; opt_clean -purge; \
		insbuf -buf sky130_fd_sc_hd__buf_2 A X; \
		tee -o $(OUT)/sintesis_area.txt stat -liberty $(LIB); \
		write_verilog -noattr -noexpr -nohex -nodec -defparam $(OUT)/$(TOP)_sky.v"
	@grep -E "Chip area|Number of cells" $(OUT)/sintesis_area.txt
	@echo "Netlist: $(OUT)/$(TOP)_sky.v   Reporte: $(OUT)/sintesis_area.txt"

sim_post: sintesis
	iverilog -o $(OUT)/sim_post.vvp -DFUNCTIONAL -DUNIT_DELAY=\#1 \
		$(TOP)_TB.v $(OUT)/$(TOP)_sky.v $(SIM_OBJS) $(SKY_OBJS)
	vvp $(OUT)/sim_post.vvp +vcd=$(OUT)/$(TOP)_post.vcd
	@echo "Formas de onda: $(OUT)/$(TOP)_post.vcd   (make ver_post)"

# ---------------------------------------------------------------- netlist del chip fabricado
tt_um_femto:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/gl.vvp -DUSE_POWER_PINS -DFUNCTIONAL -DUNIT_DELAY=\#1 \
		$(TOP)_TB.v $(TOP).v $(SIM_OBJS) $(SKY_OBJS)
	vvp $(OUT)/gl.vvp +vcd=$(OUT)/$(TOP)_gl.vcd
	@echo "Formas de onda: $(OUT)/$(TOP)_gl.vcd   (make ver_gl)"

# ---------------------------------------------------------------- diagrama
svg:
	@mkdir -p $(OUT)
	yosys -q -p "prep -top femto; write_json $(OUT)/femto.json" $(OBJS)
	netlistsvg $(OUT)/femto.json -o femto.svg
	@echo "Diagrama: femto.svg"

# ---------------------------------------------------------------- formas de onda
# Abrir en un intervalo y con el marcador en un instante (opcional):
#   make ver DESDE=93us HASTA=105us MARCA=104200ns
# ../sim_common/vista.py copia la vista .gtkw con ese zoom en $(OUT)/ver.gtkw.
VER_GTKW = $(if $(DESDE)$(MARCA),$(OUT)/ver.gtkw,$(1))
define VER_PREP
$(if $(DESDE)$(MARCA),@python3 ../sim_common/vista.py $(1) $(OUT)/ver.gtkw '$(DESDE)' '$(HASTA)' '$(MARCA)')
endef

ver:
	$(call VER_PREP,$(TOP)_sim.gtkw)
	gtkwave $(OUT)/$(TOP)_TB.vcd $(call VER_GTKW,$(TOP)_sim.gtkw)
ver_cocotb:
	$(call VER_PREP,$(TOP)_cocotb.gtkw)
	gtkwave $(OUT)/cocotb/$(TOP)_cocotb.vcd $(call VER_GTKW,$(TOP)_cocotb.gtkw)
ver_post:
	$(call VER_PREP,$(TOP)_post.gtkw)
	gtkwave $(OUT)/$(TOP)_post.vcd $(call VER_GTKW,$(TOP)_post.gtkw)
ver_gl:
	$(call VER_PREP,$(TOP)_gl.gtkw)
	gtkwave $(OUT)/$(TOP)_gl.vcd $(call VER_GTKW,$(TOP)_gl.gtkw)

clean:
	rm -rf build femto.svg $(OUT)
