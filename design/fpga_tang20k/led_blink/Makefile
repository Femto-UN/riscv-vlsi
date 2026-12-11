# Flujo 100 % abierto (OSS CAD Suite) para la Tang Primer 20K
#   make         sintetiza, enruta y genera build/blink.fs
#   make prog    carga en SRAM (se borra al apagar)
#   make flash   graba en la flash SPI (queda permanente)
#   make detect  verifica que la FPGA está conectada
#   make clean   borra build/
TOP    := blink
SRC    := src/blink.v
CST    := constraints/tang20k.cst
DEVICE := GW2A-LV18PG256C8/I7
FAMILY := GW2A-18
FREQ   := 27

BUILD  := build
FS     := $(BUILD)/$(TOP).fs

.PHONY: all prog flash detect clean

all: $(FS)

$(BUILD)/$(TOP).json: $(SRC)
	mkdir -p $(BUILD)
	yosys -q -p "read_verilog $(SRC); synth_gowin -top $(TOP) -json $@"

$(BUILD)/$(TOP)_pnr.json: $(BUILD)/$(TOP).json $(CST)
	nextpnr-himbaechel --json $< --write $@ --device $(DEVICE) \
		--vopt family=$(FAMILY) --vopt cst=$(CST) --freq $(FREQ)

$(FS): $(BUILD)/$(TOP)_pnr.json
	gowin_pack -d $(FAMILY) -o $@ $<

prog: $(FS)
	openFPGALoader -b tangprimer20k -m $<

flash: $(FS)
	openFPGALoader -b tangprimer20k -f $<

detect:
	openFPGALoader -b tangprimer20k --detect

clean:
	rm -rf $(BUILD)
