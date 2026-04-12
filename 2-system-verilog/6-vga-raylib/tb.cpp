#include <cstdlib>
#include "Vvga.h"
#include "verilated.h"
#include "raylib.h"

static const int W       = 800;
static const int H       = 600;
static const int H_TOTAL = 1040;   // ukupno piksela po liniji (aktivno + porchi)
static const int V_TOTAL = 666;    // ukupno linija po fremu

int main(int argc, char** argv) {
    VerilatedContext* ctx = new VerilatedContext;
    ctx->commandArgs(argc, argv);

    Vvga* dut = new Vvga{ctx};

    // ----------------------------------------------------------------
    // Raylib prozor i tekstura
    // ----------------------------------------------------------------
    InitWindow(W, H, "VGA Simulator -- 800x600 @ 72Hz");
    SetTargetFPS(72);

    // RGBA framebuffer u sistemskoj memoriji
    unsigned char* fb = (unsigned char*)calloc(W * H * 4, 1);

    // Ucitamo prazan frejm kao teksturu, zatim ga azuriramo svaki frejm
    Image  img = { fb, W, H, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 };
    Texture2D tex = LoadTextureFromImage(img);

    // ----------------------------------------------------------------
    // C++ brojaci zrcale interne brojace DUT-a (h_cnt / v_cnt)
    // ----------------------------------------------------------------
    int h = 0, v = 0;

    // Inicijalizujemo kombinacionu logiku (clk=0, h_cnt=0)
    dut->clk_i = 0;
    dut->eval();

    // ----------------------------------------------------------------
    // Petlja: svaka iteracija simulira jedan puni frejm
    // ----------------------------------------------------------------
    while (!WindowShouldClose()) {

        for (int tick = 0; tick < H_TOTAL * V_TOTAL; tick++) {

            // Citamo izlaz PRIJE rastuce ivice -- h_cnt je jos h
            if (h < W && v < H) {
                int i = (v * W + h) * 4;
                fb[i + 0] = dut->r_o;
                fb[i + 1] = dut->g_o;
                fb[i + 2] = dut->b_o;
                fb[i + 3] = 255;
            }

            // Rastucea ivica: FF azurira h_cnt -> h+1 (ili 0)
            dut->clk_i = 1;
            dut->eval();

            // Napredujemo C++ brojac da prati DUT
            if (++h == H_TOTAL) {
                h = 0;
                if (++v == V_TOTAL) v = 0;
            }

            // Padajuca ivica
            dut->clk_i = 0;
            dut->eval();
        }

        // Posaljemo frejm na GPU i iscrtamo
        UpdateTexture(tex, fb);
        BeginDrawing();
        DrawTexture(tex, 0, 0, WHITE);
        EndDrawing();
    }

    free(fb);
    UnloadTexture(tex);
    CloseWindow();
    delete dut;
    delete ctx;
    return 0;
}
