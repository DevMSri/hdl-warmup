![ci](https://github.com/DevMSri/hdl-warmup/actions/workflows/ci.yml/badge.svg)

# FPGA Development: Colorlight i9 v7.3

FPGA hardware development on the Lattice ECP5 (LFE5U-25F) of the Colorlight i9 v7.3 board.

The repository currently holds a clock-driven LED counter and an input-only UART pin verification design. Together they establish the build, programming and hardware verification workflow for later projects.

<!-- Add the GitHub Actions CI status badge here once the workflow passes -->

## Specification

| Component | Specification |
|---|---|
| Board | Colorlight i9 v7.3 with extension board |
| FPGA | Lattice ECP5 LFE5U-25F, CABGA256, speed grade 6 |
| Clock | 25 MHz |
| Programmer | On-board DAPLink (CMSIS-DAP) |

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

Timing figures are estimates from the `nextpnr-ecp5` report, not measurements on the hardware.

## Hardware verification

- [x] FPGA detected through CMSIS-DAP
- [x] Seller's reference blink programmed
- [x] Custom LED counter programmed to SRAM
- [x] UART input pin tested
- [x] SPI flash programmed and verified
- [x] Board booted from flash after power cycling

See [docs/board.md](docs/board.md) for hardware details and the pin verification record.

## Designs

**LED counter (`top.v`).** A 25-bit counter increments on each rising edge of the 25 MHz clock. Its most significant bit drives the user LED, which changes state about every 0.67 s.

**UART input probe (`uart_probe.v`).** The receive line passes through a two-flip-flop synchroniser. A falling edge activates the user LED for about 0.34 s. The design drives no UART pin.

## Build and programming

The build runs in Ubuntu under WSL2. USB programming is handled by Windows using OSS CAD Suite and `openFPGALoader`.

```bash
make lint                  # Verilator lint with -Wall
make build                 # synthesise, place and route, generate bitstream
make prog                  # load into FPGA SRAM (lost at power-off)

make build TOP=uart_probe  # build the UART probe
make prog TOP=uart_probe   # load the UART probe
```

<!-- Record the OSS CAD Suite release date here so builds can be reproduced -->

## Repository structure

```text
rtl/          Verilog designs
tb/           Simulation testbenches (planned)
formal/       Formal verification (planned)
constraints/  FPGA pin constraints
scripts/      Host-side scripts
docs/         Hardware and verification documentation
build/        Generated outputs (not committed)
```

## Roadmap

- UART transmitter and receiver
- cocotb simulation and automated testing in CI
- Register file accessible over UART
- PLL and clock-domain crossing with an asynchronous FIFO
- Formal verification of a synchronous FIFO with SymbiYosys
