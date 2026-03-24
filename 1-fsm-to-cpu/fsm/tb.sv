`timescale 1ns/1ps

module tb;

    // Clock & DUT signals
    logic clk;
    logic button;
    logic led;

    // Instantiate the FSM
    fsm uut (
        .clk_i(clk),
        .button_i(button),
        .led_o(led)
    );

    // ------------------------------------------------------------
    // Clock generator: 10 ns period (100 MHz)
    // ------------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // ------------------------------------------------------------
    // Task to drive button on falling edge
    // ------------------------------------------------------------
    task drive_button(input logic b);
        @(negedge clk);
        button = b;
    endtask

    // ------------------------------------------------------------
    // Test sequence
    // ------------------------------------------------------------
    initial begin
        // Initialize inputs
        button = 0;

        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        // Wait a few cycles
        repeat (2) @(posedge clk);

        $display("Starting FSM test...");

        // --------------------------------------------------------
        // Press button to move from state 0 -> state 1
        // --------------------------------------------------------
        drive_button(1);
        drive_button(0);  // release button

        // --------------------------------------------------------
        // Let FSM run through remaining states
        // --------------------------------------------------------
        repeat (10) @(posedge clk);

        $display("FSM test complete.");
        $finish;
    end

    // ------------------------------------------------------------
    // Optional: monitor outputs for debugging
    // ------------------------------------------------------------
    initial begin
        $display("Time\tClk\tButton\tLED");
        $monitor("%0t\t%b\t%b\t%b", $time, clk, button, led);
    end

endmodule
