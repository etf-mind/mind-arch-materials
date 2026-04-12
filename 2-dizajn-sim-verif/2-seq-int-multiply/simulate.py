#!/usr/bin/env python3

import sys
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

from sim_runner import VerilatorConfig, run_sv_binary

run_sv_binary(
    VerilatorConfig(
        top="tb",
        sources=["tb.sv", "multiplier.sv"],
    ),
    cwd=Path(__file__).parent,
)
