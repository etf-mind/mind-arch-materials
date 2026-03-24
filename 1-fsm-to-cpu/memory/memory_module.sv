// Primer 2. Memorija kakvu smo opisali na predavanju.
// - Flopujemo ulaze da presecemo potencijalnu kriticnu putanju na ulazu
// - Flopujemo izlaz da presecemo potencijalnu kriiticnu putanju na izlazu

module memory_module #(
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
)(
    input  logic                    clk_i,
    input  logic                    we_i,
    input  logic [ADDR_WIDTH-1:0]   addr_i,
    input  logic [DATA_WIDTH-1:0]   din_i,
    output logic [DATA_WIDTH-1:0]   dout_o
);

    logic [DATA_WIDTH-1:0] mem [2**ADDR_WIDTH - 1:0];

    logic                    we_r;
    logic [ADDR_WIDTH-1:0]   addr_r;
    logic [DATA_WIDTH-1:0]   din_r;

    logic [DATA_WIDTH-1:0]   dout_r;
    assign dout_o = dout_r;

    always_ff @(posedge clk_i) begin
        we_r   <= we_i;
        addr_r <= addr_i;
        din_r <= din_i;

        if (we_r) begin
            mem[addr_r] <= din_r;
        end

        dout_r <= mem[addr_r];
    end


endmodule
