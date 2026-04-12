#!/usr/bin/env python3

import sys
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

from sim_runner import run_cocotb

run_cocotb(
    verilog_sources=["fsm.sv"],
    hdl_toplevel="fsm",
    test_module="tb",
)
