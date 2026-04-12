`timescale 1ns/1ps

module tb;

    localparam int WIDTH = 32;

    logic [WIDTH-1:0] pc_curr;
    logic [11:0]      offset;
    logic             taken;
    logic [WIDTH-1:0] pc_next;

    // ------------------------------------------------------------
    // DUT - Device Under Test
    // ------------------------------------------------------------
    next_pc #(
        .WIDTH(WIDTH)
    ) dut (
        .pc_i     (pc_curr),
        .offset_i (offset),
        .taken_i  (taken),
        .pc_o     (pc_next)
    );

    // ------------------------------------------------------------
    // Check helper: drive inputs, wait for propagation, verify
    // ------------------------------------------------------------
    task check(
        input logic [WIDTH-1:0] pc_i,
        input logic [11:0]      offset_i,
        input logic             taken_i,
        input logic [WIDTH-1:0] expected
    );
        pc_curr = pc_i;
        offset  = offset_i;
        taken   = taken_i;
        #1; // let combinational logic settle

        if (pc_next === expected)
            $display("PASS | pc=%08h  offset=%0d  taken=%b  =>  pc_o=%08h",
                     pc_i, $signed(offset), taken, pc_next);
        else
            $display("FAIL | pc=%08h  offset=%0d  taken=%b  =>  pc_o=%08h  (expected %08h)",
                     pc_i, $signed(offset), taken, pc_next, expected);
    endtask

    // ------------------------------------------------------------
    // Test sequence
    // ------------------------------------------------------------
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        // No branch taken: pc + 4
        check(32'h0000_0000, 12'h000,  1'b0, 32'h0000_0004);
        check(32'h0000_0100, 12'h000,  1'b0, 32'h0000_0104);

        // Branch taken: positive offset
        check(32'h0000_0000, 12'h010,  1'b1, 32'h0000_0010); // +16
        check(32'h0000_0100, 12'h008,  1'b1, 32'h0000_0108); // +8

        // Branch taken: negative offset (backwards jump)
        check(32'h0000_0100, 12'hFF8,  1'b1, 32'h0000_00F8); // -8
        check(32'h0000_0200, 12'hF00,  1'b1, 32'h0000_0100); // -256

        $display("Done.");
        $finish;
    end

endmodule
