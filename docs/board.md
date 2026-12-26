# Board bring-up record

## Hardware

| Item | Value |
|---|---|
| Board | Colorlight i9 v7.3 with extension board (same extension board as v7.2) |
| FPGA | Lattice ECP5 LFE5U-25F (LFE5U-25F-6BG256C) |
| FPGA IDCODE | `0x41111043` |
| Package | CABGA256 |
| Speed grade | 6 |
| Clock | 25 MHz, ball P6 |
| User LED | ball P11 (shared with SODIMM pin 41) |
| I/O voltage | 3.3 V on all banks (seller, 21 Dec 2026) |
| Debugger | MuseLab DAPLink, CMSIS-DAP v1 |

nextpnr flags: `--25k --package CABGA256 --speed 6`

## Pin assignments

Pin file: `constraints/colorlight_i9_v73.lpf`

All banks run at 3.3 V, so every pin uses `LVCMOS33`. The seller's blink example sets the LED to `LVCMOS25`; the seller has since confirmed 3.3 V, and the LED was changed to `LVCMOS33` on 25 Dec 2026.

### Confirmed on hardware

| Signal | Ball | I/O standard | Function | Verification | Date |
|---|---|---|---|---|---|
| `clk` | P6 | LVCMOS33 | 25 MHz oscillator | Seller's blink and own LED counter | 22 Dec 2026 |
| `led` | P11 | LVCMOS33 | User LED | Seller's blink and own LED counter (tested with LVCMOS25; retest with LVCMOS33 pending) | 22 Dec 2026 |
| `uart_rx` | G12 | LVCMOS33 | FPGA receive (SODIMM pin 86) | Input-only UART probe | 22 Dec 2026 |

### Inferred, not yet tested

| Signal | Ball | I/O standard | Function | Basis |
|---|---|---|---|---|
| `uart_tx` | F15 | LVCMOS33 | FPGA transmit (SODIMM pin 84) | Same extension board as v7.2 (seller); G12 confirmed as receive |

### Do not use

| Ball or pin | Reason |
|---|---|
| R3, SODIMM pins 64 and 150 | The seller's SODIMM table lists R3 on both pins; the seller is rechecking the table |

## Seller answers

From JohnnyWu (Muse Lab), by email, 21 Dec 2026:

| Question | Answer |
|---|---|
| Does the extension board's DAPLink program the v7.3? | Yes. Programming is the same as v7.2; both use the same extension board. Matches the IDCODE test on 22 Dec 2026 |
| Is the DAPLink serial port on F15 (TX) and G12 (RX)? | Not answered directly; covered by "same extension board". G12 confirmed on hardware |
| When will the Ethernet PHY pins be published? | Ethernet and SDRAM pin mapping expected within 2 weeks (by about 4 Jan 2027) |
| Do the PHYs add the RGMII clock delays? | Not answered |
| Which SODIMM pin is R3 on? | The seller will recheck the SODIMM pinout and publish a final version |
| What voltage does each bank use? | All I/O runs at 3.3 V |
| Is a v7.3 schematic available? | Not answered |

Seller's v7.3 files: [colorlight_i9_v7.3.md](https://github.com/wuxx/Colorlight-FPGA-Projects/blob/master/colorlight_i9_v7.3.md) and [i9_v7.3/blink](https://github.com/wuxx/Colorlight-FPGA-Projects/tree/master/src/i9_v7.3/blink).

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
- OSS CAD Suite release: 20261222 (22 Dec 2026), on both Ubuntu and Windows

### Ubuntu (build)

| Tool | Version |
|---|---|
| Yosys | 0.72+51 (git `8721d6128`) |
| nextpnr-ecp5 | 0.11.1-223-gec257878 |
| Verilator | 5.055 devel (`v5.054-681-gd0b4a4a45`, modified) |

### Windows (programming)

| Tool | Version |
|---|---|
| openFPGALoader | 1.2.0 |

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

- Retest the LED counter with the LED set to `LVCMOS33` and add the result to the test log.
- Test `uart_tx` (F15) with a UART echo or transmit design.
- Check the seller's repository around 4 to 8 Jan 2027 for the Ethernet PHY and SDRAM pins. Add MDC, MDIO and RESET to the pin file as "from seller, not yet tested".
- Ask again whether the PHYs add the RGMII clock delays when the Ethernet pins are published.
- Wait for the seller's final SODIMM table before using R3.
- SPI flash and JTAG pad pins are not published; neither is needed while the DAPLink programs the board.
