![ci](https://github.com/DevMSri/hdl-warmup/actions/workflows/ci.yml/badge.svg)

# FPGA Development: Colorlight i9 v7.3

FPGA hardware development on the Lattice ECP5 (LFE5U-25F) of the Colorlight i9 v7.3 board.

The repository currently holds a clock-driven LED counter, an input-only UART pin verification design and a UART transmit test with a cocotb simulation. Together they establish the build, programming and hardware verification workflow for later projects.

## Specification

| Component | Specification |
|---|---|
| Board | Colorlight i9 v7.3 with extension board |
| FPGA | Lattice ECP5 LFE5U-25F, CABGA256, speed grade 6 |
| Clock | 25 MHz |
| I/O voltage | 3.3 V on all banks (confirmed by the seller, 21 Dec 2026) |
| Programmer | On-board DAPLink (CMSIS-DAP) on the extension board |

## Architecture

LED counter (`top.v`):

```mermaid
flowchart LR
    A[25 MHz oscillator, P6] --> B[25-bit counter]
    B -->|bit 24| C[User LED, P11]
```

UART input probe (`uart_probe.v`):

```mermaid
flowchart LR
    A[UART RX, G12] --> B[Two-flip-flop synchroniser]
    B --> C[Falling-edge detector]
    C --> D[Hold timer, 0.34 s]
    D --> E[User LED, P11]
```

## Results

LED counter implementation:

| Metric | Result |
|---|---|
| LUTs used | 27 |
| Flip-flops used | 25 |
| Required clock frequency | 25 MHz |
| Estimated maximum frequency | 291.29 MHz |
| Timing margin | about 11.65x |

Timing figures are estimates from the `nextpnr-ecp5` report (version 0.11.1-223-gec257878, OSS CAD Suite 20261222), not measurements on the hardware. The estimate changes slightly between tool versions.

## Hardware verification

- [x] FPGA detected through CMSIS-DAP (IDCODE `0x41111043`)
- [x] Seller's reference blink programmed
- [x] Custom LED counter programmed to SRAM
- [x] UART receive pin (G12) confirmed with an input-only probe
- [x] SPI flash programmed and verified
- [x] Board booted from flash after power cycling
- [x] UART transmit pin (F15), with the UART transmit test

See [docs/board.md](docs/board.md) for hardware details, the pin verification record and the seller's answers.

## Designs

**LED counter (`top.v`).** A 25-bit counter increments on each rising edge of the 25 MHz clock. Its most significant bit drives the user LED, which changes state about every 0.67 s.

**UART input probe (`uart_probe.v`).** The receive line passes through a two-flip-flop synchroniser. A falling edge activates the user LED for about 0.34 s. The design drives no UART pin, so it is safe to run before the pin directions are confirmed.

## Build and programming

The build runs in Ubuntu 26.04 under WSL2 with OSS CAD Suite 20261222. USB programming is handled by Windows using OSS CAD Suite and `openFPGALoader`.

```bash
make lint                  # Verilator lint with -Wall
make test                  # cocotb simulation (needs uv and Icarus Verilog)
make build                 # synthesise, place and route, generate bitstream
make prog                  # load into FPGA SRAM (lost at power-off)

make build TOP=uart_probe  # build the UART probe
make prog TOP=uart_probe   # load the UART probe
```

`make lint` passes `-Wno-PROCASSINIT`. Verilator warns about start values on registers, such as `reg [24:0] count = 0`. On the ECP5 these values are loaded into the flip-flops when the FPGA is configured, so they are safe here.

`make prog` copies the bitstream to the Windows temporary folder and programs it from there. Set `WIN_TEMP` in the Makefile, or on the command line, to your own Windows temporary folder.

## Repository structure

```text
rtl/          Verilog designs
constraints/  FPGA pin constraints
docs/         Hardware and verification documentation
tb/           Simulation testbenches
formal/       Formal verification (planned)
scripts/      Host-side scripts (planned)
build/        Generated outputs (not committed)
```

## Roadmap

- UART transmitter and receiver, with a 1 MB loopback test on the board
- cocotb simulation and automated testing in CI
- Register file accessible over UART
- PLL and clock-domain crossing with an asynchronous FIFO
- Formal verification of a synchronous FIFO with SymbiYosys
- Ethernet PHY management (MDIO) once the seller publishes the PHY pins
