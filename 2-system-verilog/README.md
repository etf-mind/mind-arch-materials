# 2. Dizajn, simulacija i verifikacija

Ovaj deo materijala pokazuje praktičan tok rada za digitalni dizajn: od jednostavne kombinacione logike, preko sekvencijalnih kola i FSM-a, do različitih testbench pristupa (SystemVerilog, C++ i cocotb). Cilj je da se isti tip problema vidi kroz više alata i stilova verifikacije, kako biste lakše uporedili pristupe i rezultate.

## Potreban setup

- `python3` (preporuka 3.10+)
- `verilator`
- `make` i C++ kompajler (`g++`)
- za `5-fsm-cocotb`: `pip install cocotb` (ili instalacija iz `pyproject.toml`)
- za `6-vga-raylib`: `raylib` i `pkg-config`

## Pokretanje primera

Svi primeri imaju lokalni `simulate.py` koji koristi zajednicku logiku iz `sim_runner.py`, tako da je pokretanje isto za svaki primer:

Iz root foldera ovog dela (`2-dizajn-sim-verif`) pokrenite:

- `cd 1-comb-next-pc && python3 simulate.py`
- `cd 2-seq-int-multiply && python3 simulate.py`
- `cd 4-fsm-cpp-tb && python3 simulate.py`
- `cd 5-fsm-cocotb && python3 simulate.py`
- `cd 6-vga-raylib && python3 simulate.py`

## Kako da dodate novi primer (koriscenje `sim_runner.py`)

Ako zelite da napravite svoj primer, najjednostavnije je da u novom folderu dodate lokalni `simulate.py` koji poziva zajednicke funkcije iz `../sim_runner.py`.

Minimalni primer za SystemVerilog testbench (`run_sv_binary`):

```python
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
        sources=["tb.sv", "my_design.sv"],
    ),
    cwd=Path(__file__).parent,
)
```

Kratko objasnjenje:

- `top` je top modul koji Verilator pokrece (u vecini primera je `tb`).
- `sources` je lista SV fajlova relativno na folder primera.
- `cwd=Path(__file__).parent` osigurava da se komande izvrse iz foldera tog primera.

Ako vam treba drugi tip toka, u `sim_runner.py` vec postoje:

- `run_cpp_tb(...)` za C++ testbench (`tb.cpp`).
- `run_cocotb(...)` za cocotb testove (`tb.py`).

Prakticno: kopirajte `simulate.py` iz najslicnijeg postojećeg primera, izmenite `top` i `sources`, pa pokrenite `python3 simulate.py` iz tog foldera.

Napomena: `3-sel-cascade-vs-mux` služi za poređenje implementacija selektora (`sel_cascade` vs `sel_mux`) i može se simulirati po potrebi sopstvenim testbench-om.
