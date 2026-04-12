#include "Vfsm.h"
#include "verilated.h"
#include "verilated_vcd_c.h"

static vluint64_t sim_time = 0;

void tick(Vfsm* dut, VerilatedVcdC* tfp) {
    dut->clk_i = 0;
    dut->eval();
    tfp->dump(sim_time++);

    dut->clk_i = 1;
    dut->eval();
    tfp->dump(sim_time++);
}

int main(int argc, char** argv) {
    VerilatedContext* ctx = new VerilatedContext;
    ctx->commandArgs(argc, argv);
    ctx->traceEverOn(true);

    Vfsm* dut = new Vfsm{ctx};

    VerilatedVcdC* tfp = new VerilatedVcdC;
    dut->trace(tfp, 99);
    tfp->open("wave.vcd");

    // ------------------------------------------------------------
    // Inicijalizacija
    // ------------------------------------------------------------
    dut->clk_i    = 0;
    dut->button_i = 0;
    dut->eval();

    // ------------------------------------------------------------
    // Test: pritisak dugmeta -> LED ostaje upaljen 3 takta
    // ------------------------------------------------------------
    tick(dut, tfp);  // idle

    dut->button_i = 1;
    tick(dut, tfp);  // S0 -> S1, led = 1
    dut->button_i = 0;

    tick(dut, tfp);  // S1 -> S2, led = 1
    tick(dut, tfp);  // S2 -> S3, led = 1
    tick(dut, tfp);  // S3 -> S0, led = 0

    // ------------------------------------------------------------
    // Provjera
    // ------------------------------------------------------------
    if (dut->led_o == 0)
        printf("PASS: led ugasjen nakon 3 takta\n");
    else
        printf("FAIL: led treba biti ugasjen\n");

    tfp->close();
    delete dut;
    delete ctx;
    return 0;
}
