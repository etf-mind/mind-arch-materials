module selector #(
    parameter int WIDTH = 32
) (
    input  logic [3:0]       sel_i,   // one-hot: tacno jedan bit aktivan
    input  logic [WIDTH-1:0] a_i,
    input  logic [WIDTH-1:0] b_i,
    input  logic [WIDTH-1:0] c_i,
    input  logic [WIDTH-1:0] d_i,
    output logic [WIDTH-1:0] f_o
);

    always_comb begin
        unique case (sel_i)
            4'b0001: f_o = a_i;
            4'b0010: f_o = b_i;
            4'b0100: f_o = c_i;
            4'b1000: f_o = d_i;
        endcase
    end

endmodule
