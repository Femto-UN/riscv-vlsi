# Controlador de flash SPI del femtoRV original (MappedSPIFlash.v, versión anterior a la del chip
# fabricado, que está en design/femto_UN_fabricated/src) con el modelo de flash
#   make sim   simula el controlador leyendo la flash → make ver
#   make clean
TOP = spi_flash
# Carpeta de salidas (simulación, formas de onda, reportes). Otra: make OUT=/tmp/otra
OUT ?= /tmp/$(TOP)
include ../../../sim_common/salidas.mk
include ../../../sim_common/vista.mk

sim:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/spi_flash.vvp -DBENCH -DSIM MappedSPIFlash_TB.v MappedSPIFlash.v ../sim_spi_flash/spiflash.v
	cd $(OUT) && vvp spi_flash.vvp +firmware=$(CURDIR)/../../firmware_flash.hex

ver:   ; $(call GTKWAVE,$(OUT)/MappedSPIFlash_TB.vcd,MappedSPIFlash_TB.gtkw)
clean: ; rm -rf $(OUT)
.PHONY: sim ver clean
