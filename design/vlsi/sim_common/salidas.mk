# Carpeta de salidas de simulación y síntesis (ejecutables, VCD, netlists, resultados).
#
# Cada Makefile define su carpeta ANTES de incluir este archivo, por ejemplo:
#     OUT ?= /tmp/$(TOP)
# y se puede cambiar al llamar a make:   make sim OUT=/tmp/otra_carpeta
#
# Este archivo solo revisa OUT antes de correr nada, para que un valor equivocado
# no haga fallar la simulación ni borre algo con "make clean".

DESIGN_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))../..)

# Si un Makefile no definió OUT, se usa /tmp/<nombre de su carpeta>
OUT ?= /tmp/$(notdir $(CURDIR))

# Ruta absoluta y sin "/" al final (sirve aunque se pase OUT=salidas o OUT=/tmp/x/)
override OUT := $(abspath $(strip $(OUT)))

# Revisiones: OUT no puede quedar vacío, tener espacios ni ser una carpeta que
# "make clean" no debe borrar
ifeq ($(OUT),)
  $(error OUT está vacío. Usar, por ejemplo: make OUT=/tmp/$(notdir $(CURDIR)))
endif
ifneq ($(words $(OUT)),1)
  $(error OUT="$(OUT)" tiene espacios. Usar una ruta sin espacios)
endif
ifneq ($(filter $(OUT),/ /tmp /dev/shm /home $(abspath $(HOME)) $(CURDIR) $(abspath $(DESIGN_DIR)/..)),)
  $(error OUT=$(OUT) no se puede usar: "make clean" la borraría. Usar una subcarpeta, por ejemplo /tmp/$(notdir $(CURDIR)))
endif

# La carpeta se crea de una vez; si existe pero es de otro usuario (computador
# compartido), se avisa en lugar de fallar a mitad de la simulación
_out_ok := $(shell mkdir -p '$(OUT)' 2>/dev/null && [ -w '$(OUT)' ] && echo si)
ifneq ($(_out_ok),si)
  $(error No se puede escribir en $(OUT) (¿la creó otro usuario?). Usar otra: make OUT=/tmp/$(USER)_$(notdir $(OUT)))
endif
