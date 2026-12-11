# Abrir GTKWave con una vista (.gtkw) y, si se piden, un intervalo y un marcador:
#   make ver DESDE=93us HASTA=105us MARCA=104200ns
# vista.py copia la vista con ese zoom en $(OUT)/ver.gtkw (sin Tcl: sirve en cualquier
# versión de GTKWave). Se incluye después de salidas.mk.
#   uso en un Makefile:  ver: ; $(call GTKWAVE,$(OUT)/archivo.vcd,vista.gtkw)
VISTA_PY := $(DESIGN_DIR)/vlsi/sim_common/vista.py
GTKWAVE   = $(if $(DESDE)$(MARCA),python3 $(VISTA_PY) $(2) $(OUT)/ver.gtkw '$(DESDE)' '$(HASTA)' '$(MARCA)' && gtkwave $(1) $(OUT)/ver.gtkw,gtkwave $(1) $(2))
