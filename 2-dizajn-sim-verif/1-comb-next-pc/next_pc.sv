/*
 * Kombinaciona logika za izracunavanje PC sledece instrukcije
 * - pc_i     -> Trenutna vrednost Program Counter registra
 * - offset_i -> Oznaceni 12bitni pomeraj za slucaj da je usov skoka ispunjen
 * - taken_i  -> Da li je uslov skoka ispunjen
 * - pc_o     <- Sledeca vrednost Program Counter Registra.
 */
module next_pc #(
    parameter int WIDTH = 32
) (
    input  logic [WIDTH-1:0] pc_i,
    input  logic [11:0]      offset_i,
    input  logic             taken_i,
    output logic [WIDTH-1:0] pc_o
);

    logic [WIDTH-1:0] offset_ext;

    // -------------------------------
    // Sign extend 12-bit offset to WIDTH bits
    // -------------------------------
    assign offset_ext = {{(WIDTH-12){offset_i[11]}}, offset_i};

    // -------------------------------
    // Next PC selection
    // -------------------------------
    always_comb begin
        if (taken_i)
            pc_o = pc_i + offset_ext;
        else
            pc_o = pc_i + WIDTH'(4);
    end

    //
    // assign pc_o = taken_i ? pc_i + offset_ext : pc_i + WIDTH'(4);
    //

endmodule
