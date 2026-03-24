rm -rf obj_dir
verilator --binary -j 0 -Wall tb.sv memory_module.sv --trace-vcd --trace-structs
./obj_dir/Vtb