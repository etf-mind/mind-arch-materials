rm -rf obj_dir
verilator --binary -j 0 -Wall tb.sv fsm.sv --trace-vcd --trace-structs
./obj_dir/Vtb