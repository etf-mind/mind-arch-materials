// Primer 1. FSM sa predavanja. Tri takta drzi upaljen led nakon sto se pritisne dugme.

module fsm (
    input  logic clk_i,
    input  logic button_i,
    output logic led_o
);

    typedef enum logic [1:0] {
        S0 = 2'd0,
        S1 = 2'd1,
        S2 = 2'd2,
        S3 = 2'd3
    } state_t;

    state_t state, next_state;

    // -------------------------------
    // State register
    // -------------------------------
    always_ff @(posedge clk_i) begin
        state <= next_state;
    end

    // -------------------------------
    // Next state logic
    // -------------------------------
    always_comb begin
        next_state = state;
        case(state)
            S0: next_state = button_i ? S1 : S0; // wait for button
            S1: next_state = S2;
            S2: next_state = S3;
            S3: next_state = S0;                 // loop back
            default: next_state = S0;
        endcase
    end

    // -------------------------------
    // Output logic (example: LED on in states 1-3)
    // -------------------------------
    assign led_o = (state != S0);

endmodule
