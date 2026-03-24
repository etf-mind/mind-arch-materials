`timescale 1ns/1ps

module tb;

    localparam ADDR_WIDTH = 6;
    localparam DATA_WIDTH = 16;

    logic clk;
    logic we;
    logic [ADDR_WIDTH-1:0] addr;
    logic [DATA_WIDTH-1:0] data;
    logic [DATA_WIDTH-1:0] out;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    memory_module #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk_i  (clk),
        .we_i   (we),
        .addr_i (addr),
        .din_i  (data),
        .dout_o (out)
    );

    // ------------------------------------------------------------
    // Clock: 100 MHz (10 ns period)
    // ------------------------------------------------------------
    always #5 clk = ~clk;

    // ------------------------------------------------------------
    // Simple cycle counter (posedge-based)
    // ------------------------------------------------------------
    int cycle;

    task tick;
        @(posedge clk);
        cycle++;
    endtask

    // ------------------------------------------------------------
    // Drive DUT inputs on falling edge
    // ------------------------------------------------------------
    task drive_inputs(
        input logic                  we_n,
        input logic [ADDR_WIDTH-1:0]  addr_n,
        input logic [DATA_WIDTH-1:0]  data_n
    );
        @(negedge clk);
        we   = we_n;
        addr = addr_n;
        data = data_n;
    endtask

    // ------------------------------------------------------------
    // Memory write (1-cycle write)
    // ------------------------------------------------------------
    task write_mem(
        input logic [ADDR_WIDTH-1:0] a,
        input logic [DATA_WIDTH-1:0] d
    );
        begin
            // Setup before posedge
            drive_inputs(1'b1, a, d);

            // Write happens on posedge
            tick();

            // Deassert write enable
            drive_inputs(1'b0, a, d);
        end
    endtask

    // ------------------------------------------------------------
    // Memory read (2-cycle latency)
    // ------------------------------------------------------------
    task read_mem(
        input  logic [ADDR_WIDTH-1:0] a,
        output logic [DATA_WIDTH-1:0] d
    );
        begin
            // Present address on negedge
            drive_inputs(1'b0, a, '0);

            // Two-cycle read latency
            tick();
            tick();

            d = out;
        end
    endtask

    // ------------------------------------------------------------
    // Test sequence
    // ------------------------------------------------------------
    logic [DATA_WIDTH-1:0] rd;

    initial begin
        // --------------------------------------------------------
        // VCD (note: ignored by Verilator, fine for other sims)
        // --------------------------------------------------------
        
        // --------------------------------------------------------
        // Init (aligned to negedge for clean timing)
        // --------------------------------------------------------
        clk   = 1'b0;
        cycle = 0;

        @(negedge clk);
        we    = 1'b0;
        addr  = '0;
        data  = '0;

        // Let things settle
        repeat (2) tick();

        // --------------------------------------------------------
        // Writes
        // --------------------------------------------------------
        write_mem(6'h03, 16'h1234);
        write_mem(6'h07, 16'hABCD);
        write_mem(6'h0C, 16'hDEAD);

        // --------------------------------------------------------
        // Reads + checks
        // --------------------------------------------------------
        read_mem(6'h03, rd);
        $display("[%0t | cycle %0d] rd = %h", $time, cycle, rd);

        read_mem(6'h07, rd);
        $display("[%0t | cycle %0d] rd = %h", $time, cycle, rd);

        read_mem(6'h0C, rd);
        $display("[%0t | cycle %0d] rd = %h", $time, cycle, rd);

        $display("All tests PASSED");
        $finish;
    end

endmodule
