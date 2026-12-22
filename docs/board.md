# Board bring-up record

## Hardware

| Item | Value |
|---|---|
| Board | Colorlight i9 v7.3 with extension board |
| FPGA | Lattice ECP5 LFE5U-25F (LFE5U-25F-6BG256C) |
| FPGA IDCODE | `0x41111043` |
| Package | CABGA256 |
| Speed grade | 6 |
| Clock | 25 MHz, ball P6 |
| User LED | ball P11 (shared with SODIMM pin 41) |
| Debugger | MuseLab DAPLink, CMSIS-DAP v1 |

nextpnr flags: `--25k --package CABGA256 --speed 6`

## Pin assignments

Pin file: `constraints/colorlight_i9_v73.lpf`

### Confirmed on hardware

| Signal | Ball | I/O standard | Function | Verification | Date |
|---|---|---|---|---|---|
| `clk` | P6 | LVCMOS33 | 25 MHz oscillator | Seller's blink and own LED counter | 22 Dec 2026 |
| `led` | P11 | LVCMOS25 | User LED | Seller's blink and own LED counter | 22 Dec 2026 |
| `uart_rx` | G12 | LVCMOS33 | FPGA receive (SODIMM pin 86) | Input-only UART probe | 22 Dec 2026 |

### Inferred, not yet tested

| Signal | Ball | I/O standard | Function | Basis |
|---|---|---|---|---|
| `uart_tx` | F15 | LVCMOS33 | FPGA transmit (SODIMM pin 84) | Paired DAPLink wiring; G12 confirmed as receive |

## Programming

Designs are built in Ubuntu and programmed from Windows PowerShell:

```powershell
& "C:\tools\oss-cad-suite\environment.ps1"

# SRAM (lost at power-off)
openFPGALoader -c cmsisdap <path to .bit>

# SPI flash, with verification
openFPGALoader -c cmsisdap -f <path to .bit> --verify
```

If the first flash write fails because the flash is protected, run `openFPGALoader -c cmsisdap --unprotect-flash --bulk-erase` first. This erases the flash.

## Toolchain

- Host: Windows 11
- Build environment: Ubuntu 26.04 on WSL2
- Programming environment: Windows PowerShell

### Windows (programming)

| Tool | Version |
|---|---|
| Yosys | 0.72+51 (git `8721d6128`) |
| nextpnr-ecp5 | 0.11.1-224-ga3fdf752 |
| openFPGALoader | 1.2.0 |
| OSS CAD Suite release date | 22 Dec 2026 (`20261222`) |

### Ubuntu (build)

| Tool | Version |
|---|---|
| Yosys | 0.72+51 (git `8721d6128`) |
| nextpnr-ecp5 | 0.11.1-223-gec257878 |
| Verilator | 5.055 devel (`v5.054-681-gd0b4a4a45`, modified) |
| OSS CAD Suite release date | 22 Dec 2026 (`20261222`) |

## Test log

| Date | Test | Result |
|---|---|---|
| 22 Dec 2026 | FPGA IDCODE detection | PASS |
| 22 Dec 2026 | Seller's blink bitstream | PASS |
| 22 Dec 2026 | Own LED counter from SRAM | PASS |
| 22 Dec 2026 | UART input-only probe (PuTTY, 115200 baud) | PASS |
| 22 Dec 2026 | SPI flash programming and `--verify` | PASS |
| 22 Dec 2026 | Flash boot after power cycle | PASS |

The UART probe is an input-only design and drives no UART pin.

## Open items

- Test `uart_tx` (F15) with a UART echo or transmit design.
- Ethernet PHY, SDRAM, SPI flash and JTAG pad pins are not yet published by the seller.
- Do not use ball R3: the seller's SODIMM table lists it on two pins (64 and 150).
