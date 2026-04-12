import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# Helper korutina - enkapsulira "pritisak dugmeta jedan takt"
async def press_button(dut):
    dut.button_i.value = 1
    await FallingEdge(dut.clk_i)
    dut.button_i.value = 0


# Helper korutina - ceka N taktova
async def wait_cycles(dut, n):
    for _ in range(n):
        await FallingEdge(dut.clk_i)


@cocotb.test()
async def test_fsm(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start())

    dut.button_i.value = 0
    await wait_cycles(dut, 1)  # idle

    await press_button(dut)  # S0 -> S1
    assert dut.led_o.value == 1, "takt 1: led treba biti upaljen"

    await wait_cycles(dut, 2)  # S1 -> S2 -> S3
    assert dut.led_o.value == 1, "takt 3: led treba biti upaljen"

    await wait_cycles(dut, 1)  # S3 -> S0
    assert dut.led_o.value == 0, "takt 4: led treba biti ugasjen"


@cocotb.test()
async def test_fsm_visestruki_pritisak(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start())

    dut.button_i.value = 0
    await wait_cycles(dut, 1)

    # Dva uzastopna pritiska - drugi se ignorise dok FSM nije u S0
    await press_button(dut)
    await press_button(dut)  # treba biti ignorisan (FSM je u S1, ne S0)

    assert dut.led_o.value == 1

    await wait_cycles(dut, 3)  # dovrsi ciklus do S0
    assert dut.led_o.value == 0, "led treba biti ugasjen nakon ciklusa"
