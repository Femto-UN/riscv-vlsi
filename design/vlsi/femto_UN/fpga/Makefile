# femto_UN en la Tang Primer 20K Dock
#
#   make bitstream_oss bitstream con el OSS CAD Suite (Yosys + nextpnr + gowin_pack), sin Gowin
#   make prog_oss      carga ese bitstream en la FPGA (se pierde al apagar)
#   make flash_oss     lo graba en la flash de configuración (queda al apagar)
#   make bitstream     el mismo bitstream con Gowin EDA (gw_sh)
#   make prog          carga el bitstream de Gowin
#   make esp-firmware  genera esp32_flash_emu/firmware.h desde el programa de prueba
#   make esp-upload    compila y sube el emulador de flash al ESP32-C6 (arduino-cli)
#
# El programa de prueba lo genera la simulación:  cd ../../tinytapeout && make cocotb
# (archivo tinytapeout/build/cocotb/programa_fpga.bin)

FS      = build/femto_tang20k/impl/pnr/femto_tang20k.fs
BIN    ?= ../../tinytapeout/build/cocotb/programa_fpga.bin
ESP     = $(CURDIR)/esp32_flash_emu
ARDUINO ?= arduino-cli
PORT    ?= /dev/ttyACM0

.PHONY: bitstream prog bitstream_oss prog_oss flash_oss esp-firmware esp-upload clean

# ---------------------------------------------------------------- flujo abierto (OSS CAD Suite)
# Igual al del LED blink (design/fpga_tang20k/led_blink): Yosys sintetiza para la
# familia GW2A, nextpnr-himbaechel ubica y enruta, gowin_pack arma el bitstream.
RTL     = $(addprefix ../src/,femto.v femtorv32_quark_un_irq.v MappedSPIBus.v perip_uart.v uart.v)
OSS     = build_oss
FS_OSS  = $(OSS)/femto_tang20k.fs
DEVICE  = GW2A-LV18PG256C8/I7
FAMILY ?= GW2A-18C

bitstream_oss: $(FS_OSS)

$(OSS)/femto_tang20k.json: $(RTL) top_tang20k.v
	@mkdir -p $(OSS)
	yosys -q -l $(OSS)/yosys.log -p "read_verilog -sv $^; synth_gowin -top top_tang20k -family gw2a -json $@"

$(OSS)/femto_tang20k_pnr.json: $(OSS)/femto_tang20k.json tang20k.cst
	nextpnr-himbaechel --json $< --write $@ --device $(DEVICE) \
		--vopt family=$(FAMILY) --vopt cst=tang20k.cst --freq 24 -l $(OSS)/nextpnr.log

$(FS_OSS): $(OSS)/femto_tang20k_pnr.json
	gowin_pack -d $(FAMILY) -o $@ $<
	@ls -la $@

prog_oss: $(FS_OSS)
	openFPGALoader -b tangprimer20k -m $<

flash_oss: $(FS_OSS)
	openFPGALoader -b tangprimer20k -f $<

# ---------------------------------------------------------------- Gowin EDA

bitstream:
	QT_QPA_PLATFORM=offscreen gw_sh build.tcl
	@ls -la $(FS)

prog:
	openFPGALoader -b tangprimer20k $(FS)

esp-firmware:
	python3 bin2h.py $(BIN) $(ESP)/firmware.h

esp-upload:
	$(ARDUINO) compile --fqbn esp32:esp32:esp32c6 $(ESP)
	$(ARDUINO) upload -p $(PORT) --fqbn esp32:esp32:esp32c6 $(ESP)

clean:
	rm -rf build $(OSS)
