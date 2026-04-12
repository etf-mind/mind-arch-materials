`timescale 1ns/1ps

module tb;

    localparam int WIDTH = 8;

    logic clk;
    logic rst_n;
    logic start;
    logic [WIDTH-1:0]   left, right;
    logic [2*WIDTH-1:0] result;
    logic busy;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    multiplier #(
        .WIDTH(WIDTH)
    ) dut (
        .clk_i    (clk),
        .rst_ni   (rst_n),
        .start_i  (start),
        .left_i   (left),
        .right_i  (right),
        .result_o (result),
        .busy_o   (busy)
    );

    // ------------------------------------------------------------
    // Clock: 100 MHz (10 ns period)
    // ------------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // ------------------------------------------------------------
    // Cycle counter
    // ------------------------------------------------------------
    int cycle;
    always_ff @(posedge clk) cycle <= cycle + 1;

    // ------------------------------------------------------------
    // Run a multiplication and check the result
    // ------------------------------------------------------------
    task do_multiply(
        input logic [WIDTH-1:0]   op_left,
        input logic [WIDTH-1:0]   op_right,
        input logic [2*WIDTH-1:0] expected
    );
        // Drive inputs and assert start on negedge
        @(negedge clk);
        left  = op_left;
        right = op_right;
        start = 1'b1;

        // Deassert start after one cycle
        @(negedge clk);
        start = 1'b0;

        // Wait for busy to fall (result ready)
        do @(posedge clk); while (busy);

        if (result == expected)
            $display("[cycle %0d] %0d x %0d = %0d  PASS", cycle, op_left, op_right, result);
        else
            $display("[cycle %0d] %0d x %0d = %0d  FAIL (expected %0d)", cycle, op_left, op_right, result, expected);
    endtask

    // ------------------------------------------------------------
    // Test sequence
    // ------------------------------------------------------------
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        // Init
        clk   = 0;
        cycle = 0;
        rst_n = 0;
        start = 0;
        left  = 0;
        right = 0;

        // Reset for 2 cycles then release
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // Test cases
        do_multiply(3,  4,  12);
        do_multiply(7,  5,  35);
        do_multiply(1,  8,   8);
        do_multiply(0,  5,   0);  // left = 0
        do_multiply(5,  0,   0);  // right = 0

        $display("Done.");
        $finish;
    end

    // ------------------------------------------------------------
    // Monitor
    // ------------------------------------------------------------
    initial begin
        $display("Time\t\tBusy\tResult");
        $monitor("%0t\t%b\t%0d", $time, busy, result);
    end

endmodule
