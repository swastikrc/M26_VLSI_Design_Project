// ============================================================================
//  VLSI Design course project, Part III Q1
//  4-bit Carry Look-Ahead (CLA) adder -- behavioural description
//
//  Module structure follows Fig. 1(ii) of the project document:
//    Propagate & Generate (P/G)  ->  Carry look-ahead (CLA)  ->  Sum block
//
//    p_i = a_i XOR b_i            g_i = a_i AND b_i
//    c_(i+1) = g_i + p_i . c_i    (expanded below so that EVERY carry is
//                                  computed directly from p, g and c0 --
//                                  no carry ripples from one bit to the next)
//    s_i = p_i XOR c_i
// ============================================================================
`timescale 1ns / 1ps

module cla4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,     // c0
    output reg  [3:0] sum,
    output reg        cout     // c4
);
    // internal signals (kept as regs so they appear in the waveform dump)
    reg [3:0] p;   // propagate
    reg [3:0] g;   // generate
    reg [4:0] c;   // carries c0..c4

    always @(*) begin
        // ---- Propagate & Generate block ----
        p = a ^ b;
        g = a & b;

        // ---- Carry look-ahead block (two-level sum-of-products) ----
        c[0] = cin;
        c[1] = g[0] | (p[0] & c[0]);
        c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0]);
        c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0])
                    | (p[2] & p[1] & p[0] & c[0]);
        c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1])
                    | (p[3] & p[2] & p[1] & g[0])
                    | (p[3] & p[2] & p[1] & p[0] & c[0]);

        // ---- Sum block ----
        sum  = p ^ c[3:0];
        cout = c[4];
    end
endmodule


// ============================================================================
//  Registered 4-bit CLA, as in Fig. 1(i): D flip-flops on the inputs and the
//  outputs. Inputs present before a rising clock edge are captured on that
//  edge; their sum and carry appear at the outputs on the NEXT rising edge.
//  C0 is registered together with A and B so the whole adder is launched by
//  the same clock edge. rst is a synchronous reset (clears all registers), used
//  only to start the simulation / FPGA from a known state.
// ============================================================================
module cla4_reg (
    input  wire       clk,
    input  wire       rst,
    input  wire [3:0] a_in,
    input  wire [3:0] b_in,
    input  wire       cin_in,
    output reg  [3:0] sum_q,
    output reg        cout_q
);
    reg  [3:0] a_q, b_q;
    reg        cin_q;
    wire [3:0] sum_d;
    wire       cout_d;

    // input registers
    always @(posedge clk) begin
        if (rst) begin
            a_q <= 4'b0;  b_q <= 4'b0;  cin_q <= 1'b0;
        end else begin
            a_q <= a_in;  b_q <= b_in;  cin_q <= cin_in;
        end
    end

    cla4 u_cla (.a(a_q), .b(b_q), .cin(cin_q), .sum(sum_d), .cout(cout_d));

    // output registers
    always @(posedge clk) begin
        if (rst) begin
            sum_q <= 4'b0;  cout_q <= 1'b0;
        end else begin
            sum_q <= sum_d; cout_q <= cout_d;
        end
    end
endmodule
