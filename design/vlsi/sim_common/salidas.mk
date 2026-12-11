# Carpeta de salidas de simulación (ejecutables, VCD, resultados), en memoria RAM
# para no desgastar el disco.
#   - /tmp si está montado como tmpfs (Fedora)
#   - /dev/shm en caso contrario (Ubuntu, WSL), que es tmpfs en todos los Linux
# Cada carpeta del repo usa su propia subcarpeta, por ejemplo
#   /tmp/riscv-vlsi/vlsi/tinytapeout   o   /dev/shm/riscv-vlsi/femto_UN_fabricated/verification
# Se puede cambiar con:  make sim OUT=otra/carpeta
# Al apagar el computador se borra: lo que se quiera conservar se copia al repo.

DESIGN_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))../..)
RAM_DIR  := $(shell [ "$$(stat -f -c %T /tmp 2>/dev/null)" = tmpfs ] && echo /tmp || echo /dev/shm)
OUT      ?= $(RAM_DIR)/riscv-vlsi/$(patsubst $(DESIGN_DIR)/%,%,$(CURDIR))
