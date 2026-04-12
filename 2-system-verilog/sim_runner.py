#!/usr/bin/env python3

from __future__ import annotations

import shutil
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable


# Konfiguracija zajednicka za Verilator tokove.
@dataclass
class VerilatorConfig:
    top: str
    sources: list[str]
    obj_dir: str = "obj_dir"
    base_flags: list[str] = field(
        default_factory=lambda: ["-j", "0", "-Wall", "--trace-vcd", "--trace-structs"]
    )
    extra_flags: list[str] = field(default_factory=list)


# Pokreni komandu, ispisi je i prekini skriptu ako padne.
def run_cmd(cmd: list[str], cwd: Path | None = None) -> None:
    print("Running:", " ".join(cmd))
    result = subprocess.run(cmd, cwd=str(cwd) if cwd else None)
    if result.returncode != 0:
        sys.exit(result.returncode)


# Ukloni prethodni build direktorijum da simulacija krece od cistog stanja.
def clean_obj_dir(obj_dir: str, cwd: Path | None = None) -> None:
    build_path = (cwd / obj_dir) if cwd else Path(obj_dir)
    shutil.rmtree(build_path, ignore_errors=True)


# Tok za SV testbench: Verilator --binary i direktno pokretanje modela.
def run_sv_binary(cfg: VerilatorConfig, cwd: Path | None = None) -> None:
    clean_obj_dir(cfg.obj_dir, cwd)
    verilator_cmd = [
        "verilator",
        "--binary",
        "--top-module",
        cfg.top,
        *cfg.base_flags,
        *cfg.extra_flags,
        *cfg.sources,
    ]
    run_cmd(verilator_cmd, cwd)
    run_cmd([f"./{cfg.obj_dir}/V{cfg.top}"], cwd)


# Tok za C++ testbench: --cc/--exe, pa make, pa pokretanje binara.
def run_cpp_tb(cfg: VerilatorConfig, tb_cpp: str, cwd: Path | None = None) -> None:
    clean_obj_dir(cfg.obj_dir, cwd)
    verilator_cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--top-module",
        cfg.top,
        *cfg.base_flags,
        *cfg.extra_flags,
        *cfg.sources,
        tb_cpp,
    ]
    run_cmd(verilator_cmd, cwd)
    run_cmd(["make", "-C", cfg.obj_dir, "-f", f"V{cfg.top}.mk", "-j"], cwd)
    run_cmd([f"./{cfg.obj_dir}/V{cfg.top}"], cwd)


# Vrati raylib linker flagove preko pkg-config, sa fallback-om na -lraylib.
def raylib_ldflags() -> str:
    try:
        return subprocess.check_output(["pkg-config", "--libs", "raylib"], text=True).strip()
    except Exception:
        return "-lraylib"


# Tok za cocotb: build DUT-a preko Verilator-a i zatim pokretanje Python test modula.
def run_cocotb(verilog_sources: Iterable[str], hdl_toplevel: str, test_module: str) -> None:
    from cocotb.runner import get_runner

    runner = get_runner("verilator")
    runner.build(verilog_sources=list(verilog_sources), hdl_toplevel=hdl_toplevel, always=True)
    runner.test(hdl_toplevel=hdl_toplevel, test_module=test_module)