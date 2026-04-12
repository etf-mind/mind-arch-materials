/*
 * Primer 6b: ravni 4:1 MUX za one-hot selekciju (Verilog 2005)
 */
module selector #(
    parameter WIDTH = 32
) (
    input      [3:0]       sel_i,
    input      [WIDTH-1:0] a_i,
    input      [WIDTH-1:0] b_i,
    input      [WIDTH-1:0] c_i,
    input      [WIDTH-1:0] d_i,
    output reg [WIDTH-1:0] f_o
);

    always @(*) begin
        case (sel_i)
            4'b0001: f_o = a_i;
            4'b0010: f_o = b_i;
            4'b0100: f_o = c_i;
            4'b1000: f_o = d_i;
            default: f_o = {WIDTH{1'bx}};
        endcase
    end

endmodule
