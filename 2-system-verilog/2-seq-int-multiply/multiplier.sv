// Primer 2. Sekvencijalni mnozac celih brojeva.
// Izracunava left * right kroz right uzastopnih sabiranja pomocu FSM-a.

module multiplier #(
    parameter int WIDTH = 8
) (
    input  logic               clk_i,
    input  logic               rst_ni,
    input  logic               start_i,
    input  logic [WIDTH-1:0]   left_i,
    input  logic [WIDTH-1:0]   right_i,
    output logic [2*WIDTH-1:0] result_o,
    output logic               busy_o
);

    logic [2*WIDTH-1:0] result_r;
    logic [WIDTH-1:0]   left_r;
    logic [WIDTH-1:0]   right_r;

    // -------------------------------
    // Left (ADDEND)
    // -------------------------------
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            left_r <= '0;
        end else begin
            if (start_i) begin
                left_r <= left_i;
            end
        end
    end

    // -------------------------------
    // Right (COUNTER)
    // -------------------------------
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            right_r <= '0;
        end else begin
            if (start_i) begin
                right_r <= right_i;
            end else if (right_r != '0) begin
                right_r <= right_r - 1;
            end
        end
    end

    assign busy_o = right_r != '0;

    // -------------------------------
    // Result (ACCUMULATOR)
    // -------------------------------
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            result_r <= '0;
        end else begin
            if (start_i) begin
                result_r <= '0;
            end else if (right_r != '0) begin
                result_r <= result_r + {{WIDTH{1'b0}}, left_r};
            end
        end
    end

    assign result_o = result_r;

endmodule
