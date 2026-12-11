# Controlador de la flash SPI del chip fabricado (MappedSPIFlash.v) con el modelo de flash
#   make sim   simula el controlador leyendo la flash → make ver
#   make clean
include ../../../sim_common/salidas.mk

sim:
	@mkdir -p $(OUT)
	iverilog -o $(OUT)/spi_flash.vvp -DBENCH -DSIM MappedSPIFlash_TB.v MappedSPIFlash.v ../sim_spi_flash/spiflash.v
	cd $(OUT) && vvp spi_flash.vvp +firmware=$(CURDIR)/../../firmware_flash.hex

ver:   ; gtkwave $(OUT)/MappedSPIFlash_TB.vcd MappedSPIFlash_TB.gtkw
clean: ; rm -rf $(OUT)
.PHONY: sim ver clean
