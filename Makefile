MODULE = cpu_top
SIM_DIR = sim
SIM_BIN = $(SIM_DIR)/$(MODULE)_sim
WAVE_FILE = $(SIM_DIR)/$(MODULE)/$(MODULE)_waves.vcd

.PHONY: all compile sim wave clean

all: compile sim

compile:
	@mkdir -p $(SIM_DIR)/$(MODULE)
	iverilog -g2012 -f scripts/files.f -o $(SIM_BIN)

sim: compile
	vvp $(SIM_BIN) $(if $(HEX),+HEX="$(HEX)",)

wave:
	gtkwave $(WAVE_FILE)

clean:
	rm -rf $(SIM_DIR)
