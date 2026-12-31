from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge
from cocotb_tools.runner import get_runner

BIT = 217  # clock cycles per UART bit


@cocotb.test()
async def sends_message(dut):
    cocotb.start_soon(Clock(dut.clk, 40, unit="ns").start())
    dut.gap.value = 2**24 - 10  # skip most of the 0.67 s pause

    received = bytearray()
    for _ in range(8):
        await FallingEdge(dut.uart_tx)  # start bit
        await ClockCycles(dut.clk, BIT // 2)
        assert dut.uart_tx.value == 0
        byte = 0
        for i in range(8):
            await ClockCycles(dut.clk, BIT)
            byte |= int(dut.uart_tx.value) << i
        await ClockCycles(dut.clk, BIT)
        assert dut.uart_tx.value == 1  # stop bit
        received.append(byte)

    assert received == b"F15 OK\r\n"


def test_uart_tx():
    root = Path(__file__).resolve().parent.parent
    runner = get_runner("icarus")
    runner.build(
        sources=[root / "rtl" / "uart_tx_test.v"],
        hdl_toplevel="uart_tx_test",
        build_dir=root / "sim_build",
        build_args=["-g2012"],
        timescale=("1ns", "1ps"),
        always=True,
    )
    runner.test(hdl_toplevel="uart_tx_test", test_module="test_uart_tx")
