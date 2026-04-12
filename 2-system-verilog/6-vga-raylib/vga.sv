// VGA 800x600 @ 72Hz -- VESA standard (50 MHz pixel clock)
//
// Lijeva polovina ekrana: crvena
// Desna polovina ekrana:  zelena

module vga (
    input  logic       clk_i,     // 50 MHz pixel clock
    output logic       hsync_o,
    output logic       vsync_o,
    output logic [7:0] r_o,
    output logic [7:0] g_o,
    output logic [7:0] b_o
);

    // ----------------------------------------------------------------
    // Horizontal timing (pikseli)
    // ----------------------------------------------------------------
    localparam H_ACTIVE = 800;
    localparam H_FP     = 56;   // front porch
    localparam H_SYNC   = 120;  // sync pulse
    localparam H_BP     = 64;   // back porch
    localparam H_TOTAL  = H_ACTIVE + H_FP + H_SYNC + H_BP; // 1040

    // ----------------------------------------------------------------
    // Vertical timing (linije)
    // ----------------------------------------------------------------
    localparam V_ACTIVE = 600;
    localparam V_FP     = 37;
    localparam V_SYNC   = 6;
    localparam V_BP     = 23;
    localparam V_TOTAL  = V_ACTIVE + V_FP + V_SYNC + V_BP; // 666

    logic [10:0] h_cnt;
    logic [9:0]  v_cnt;

    // ----------------------------------------------------------------
    // Brojaci
    // ----------------------------------------------------------------
    always_ff @(posedge clk_i) begin
        if (h_cnt == H_TOTAL - 1) begin
            h_cnt <= '0;
            v_cnt <= (v_cnt == V_TOTAL - 1) ? '0 : v_cnt + 1;
        end else
            h_cnt <= h_cnt + 1;
    end

    // ----------------------------------------------------------------
    // Sync impulsi (pozitivna polarnost za 800x600@72Hz)
    // ----------------------------------------------------------------
    assign hsync_o = (h_cnt >= H_ACTIVE + H_FP) &&
                     (h_cnt <  H_ACTIVE + H_FP + H_SYNC);

    assign vsync_o = (v_cnt >= V_ACTIVE + V_FP) &&
                     (v_cnt <  V_ACTIVE + V_FP + V_SYNC);

    // ----------------------------------------------------------------
    // Boja piksela
    // ----------------------------------------------------------------
    logic active;
    assign active = (h_cnt < H_ACTIVE) && (v_cnt < V_ACTIVE);

    always_comb begin
        r_o = '0; g_o = '0; b_o = '0;
        if (active) begin
            if (h_cnt < H_ACTIVE / 2) r_o = 8'hFF;  // lijeva polovina: crvena
            else                       g_o = 8'hFF;  // desna polovina:  zelena
        end
    end

endmodule
