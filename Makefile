
TOP    ?= top
RTL    := $(wildcard rtl/*.v rtl/*.sv)
LPF    := constraints/colorlight_i9_v73.lpf
DEVICE := --25k --package CABGA256 --speed 6

build/$(TOP).json: $(RTL)
	mkdir -p build
	yosys -q -l build/yosys.log -p "read_verilog -sv $(RTL); synth_ecp5 -top $(TOP) -json $@"

build/$(TOP).config: build/$(TOP).json $(LPF)
	nextpnr-ecp5 $(DEVICE) --json $< --lpf $(LPF) --textcfg $@ --log build/pnr.log

build/$(TOP).bit: build/$(TOP).config
	ecppack --compress $< $@

build: build/$(TOP).bit

# Your Windows temporary folder, as seen from WSL
WIN_TEMP ?= /mnt/c/Users/devan/AppData/Local/Temp
WIN_BIT   = $(WIN_TEMP)/hdl-warmup-$(TOP).bit

# Programs the board from Windows, because Windows owns the USB debugger
# Copy bitstream into Windows TEMP, then program from Windows
prog: build/$(TOP).bit
	cp $< $(WIN_BIT)
	powershell.exe -NoProfile -Command "& { . 'C:\tools\oss-cad-suite\environment.ps1'; openFPGALoader -c cmsisdap '$$(wslpath -w $(WIN_BIT))'; exit $$LASTEXITCODE }"

lint:
	verilator --lint-only -Wall -Wno-PROCASSINIT $(RTL) --top-module $(TOP)

test:
	uv run pytest -q tb

.PHONY: build prog lint test
