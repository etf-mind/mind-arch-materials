#!/usr/bin/env python3

import sys
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

from sim_runner import VerilatorConfig, raylib_ldflags, run_cpp_tb

run_cpp_tb(
    VerilatorConfig(
        top="vga",
        sources=["vga.sv"],
        extra_flags=["--LDFLAGS", raylib_ldflags()],
    ),
    tb_cpp="tb.cpp",
    cwd=Path(__file__).parent,
)
