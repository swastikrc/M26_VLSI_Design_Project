// ============================================================================
//  VLSI Design course project, Part III Q1
//  SIMD-reconfigurable 8-bit adder -- behavioural description
//
//  Two instances of the 4-bit CLA (cla4.v):
//    CLA0 : bits 3..0  (carry-in = cin)
//    CLA1 : bits 7..4  (carry-in = gated carry-out of CLA0)
//
//  SIMD_MODE = 0 : 8-bit mode      -> CLA0's carry-out feeds CLA1's carry-in;
//                                     {cout_hi, sum} = a + b + cin
//  SIMD_MODE = 1 : dual 4-bit mode -> inter-block carry forced to 0;
//                                     {cout_lo, sum[3:0]} = a[3:0] + b[3:0] + cin
//                                     {cout_hi, sum[7:4]} = a[7:4] + b[7:4]
//
//  Carry-gating cell: cin1 = c4_lo AND (NOT simd_mode)
// ============================================================================
`timescale 1ns / 1ps

module simd_adder8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,        // carry into CLA0 (bit 0)
    input  wire       simd_mode,  // 0: one 8-bit add, 1: two independent 4-bit adds
    output wire [7:0] sum,
    output wire       cout_lo,    // carry out of CLA0 (lower 4-bit sub-word)
    output wire       cout_hi     // carry out of CLA1: 8-bit carry (mode 0) or
                                  // upper 4-bit sub-word carry (mode 1)
);
    wire c4_lo;    // carry out of CLA0
    reg  cin1;     // carry into CLA1 after the gating cell

    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),  .sum(sum[3:0]), .cout(c4_lo));

    // ---- carry-gating cell ----
    always @(*) begin
        if (simd_mode)
            cin1 = 1'b0;     // dual 4-bit mode: block the inter-block carry
        else
            cin1 = c4_lo;    // 8-bit mode: pass the carry through
    end

    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(cin1), .sum(sum[7:4]), .cout(cout_hi));

    assign cout_lo = c4_lo;
endmodule


// ============================================================================
//  Registered SIMD adder (same input/output register arrangement as Fig. 1(i)),
//  for clocked simulation and FPGA use. simd_mode is registered with the data
//  so the mode always applies to the operands captured on the same edge.
// ============================================================================
module simd_adder8_reg (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] a_in,
    input  wire [7:0] b_in,
    input  wire       cin_in,
    input  wire       mode_in,
    output reg  [7:0] sum_q,
    output reg        cout_lo_q,
    output reg        cout_hi_q
);
    reg  [7:0] a_q, b_q;
    reg        cin_q, mode_q;
    wire [7:0] sum_d;
    wire       cout_lo_d, cout_hi_d;

    always @(posedge clk) begin
        if (rst) begin
            a_q <= 8'b0; b_q <= 8'b0; cin_q <= 1'b0; mode_q <= 1'b0;
        end else begin
            a_q <= a_in; b_q <= b_in; cin_q <= cin_in; mode_q <= mode_in;
        end
    end

    simd_adder8 u_simd (.a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q),
                        .sum(sum_d), .cout_lo(cout_lo_d), .cout_hi(cout_hi_d));

    always @(posedge clk) begin
        if (rst) begin
            sum_q <= 8'b0; cout_lo_q <= 1'b0; cout_hi_q <= 1'b0;
        end else begin
            sum_q <= sum_d; cout_lo_q <= cout_lo_d; cout_hi_q <= cout_hi_d;
        end
    end
endmodule
