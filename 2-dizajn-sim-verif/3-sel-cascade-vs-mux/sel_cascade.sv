/*
 * Primer 6a: if-else kaskada selektora
 */
module selector #(
    parameter int WIDTH = 32
) (
    input  logic [3:0]       sel_i,   // tacno jedan bit aktivan
    input  logic [WIDTH-1:0] a_i,
    input  logic [WIDTH-1:0] b_i,
    input  logic [WIDTH-1:0] c_i,
    input  logic [WIDTH-1:0] d_i,
    output logic [WIDTH-1:0] out_o
);

    always_comb begin
        if      (sel_i[0]) out_o = a_i;
        else if (sel_i[1]) out_o = b_i;
        else if (sel_i[2]) out_o = c_i;
        else               out_o = d_i;
    end

endmodule
