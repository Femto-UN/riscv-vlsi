# Librería de celdas sky130_fd_sc_hd de SkyWater 130 nm (esquina típica: 25 °C, 1,8 V)
# para sintetizar con Yosys:
#   1. si está el PDK del entorno de Tiny Tapeout (guía, sección 1.8), se usa ese;
#   2. si no, se descarga solo el archivo de la librería (13 MB) en ~/.cache/riscv-vlsi,
#      con "make lib" o la primera vez que se sintetiza.
# Otra ruta:  make sintesis LIB=<archivo .lib>   o   make sintesis PDK_ROOT=<ruta del PDK>
_goal_antes := $(.DEFAULT_GOAL)

PDK_ROOT ?= $(HOME)/ttsky25b-sdk/docker/pdk
PDK      ?= sky130A
LIB_PDK   = $(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
LIB_LOCAL = $(HOME)/.cache/riscv-vlsi/sky130_fd_sc_hd__tt_025C_1v80.lib
LIB_URL   = https://raw.githubusercontent.com/efabless/skywater-pdk-libs-sky130_fd_sc_hd/5a42fd01a0eeb2338340438443c7062e198d97a4/timing/sky130_fd_sc_hd__tt_025C_1v80.lib
LIB      ?= $(if $(wildcard $(LIB_PDK)),$(LIB_PDK),$(LIB_LOCAL))

$(LIB_LOCAL):
	@echo "Descargando la librería de celdas sky130_fd_sc_hd (13 MB) en $(dir $@)"
	@mkdir -p $(dir $@)
	curl -fL --progress-bar -o $@.tmp $(LIB_URL)
	@mv $@.tmp $@

.PHONY: lib
lib: $(LIB)
	@echo "Librería de celdas: $(LIB)"

.DEFAULT_GOAL := $(_goal_antes)
