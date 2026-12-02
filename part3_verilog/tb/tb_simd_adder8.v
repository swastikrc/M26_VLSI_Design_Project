// ============================================================================
//  Testbench for the SIMD-reconfigurable 8-bit adder (simd_adder8) and its
//  registered version (simd_adder8_reg)
//
//  Reference model
//    mode 0: {cout_hi, sum} = a + b + cin              (one 8-bit add)
//            cout_lo        = carry out of a[3:0] + b[3:0] + cin
//    mode 1: {cout_lo, sum[3:0]} = a[3:0] + b[3:0] + cin  (lower sub-word)
//            {cout_hi, sum[7:4]} = a[7:4] + b[7:4]        (upper sub-word,
//                                                          carry-in forced to 0)
//
//  Phase 1  directed vectors, 8-bit mode (waveform)
//  Phase 2  the same operands in dual 4-bit mode -> shows the carry is blocked
//  Phase 3  SIMD_MODE toggled with fixed operands (on-the-fly reconfiguration)
//  Phase 4  registered adder: mode changes every cycle together with the data
//  Phase 5  exhaustive: all 2^17 = 131072 combinations of a, b, cin in EACH mode
// ============================================================================
`timescale 1ns / 1ps

module tb_simd_adder8;
    reg  [7:0] a, b;
    reg        cin, simd_mode;
    wire [7:0] sum;
    wire       cout_lo, cout_hi;
    simd_adder8 dut (.a(a), .b(b), .cin(cin), .simd_mode(simd_mode),
                     .sum(sum), .cout_lo(cout_lo), .cout_hi(cout_hi));

    reg        clk = 1'b0, rst = 1'b1;
    reg  [7:0] a_in = 0, b_in = 0;
    reg        cin_in = 0, mode_in = 0;
    wire [7:0] sum_q;
    wire       cout_lo_q, cout_hi_q;
    simd_adder8_reg dut_r (.clk(clk), .rst(rst), .a_in(a_in), .b_in(b_in), .cin_in(cin_in),
                           .mode_in(mode_in), .sum_q(sum_q), .cout_lo_q(cout_lo_q),
                           .cout_hi_q(cout_hi_q));
    always #5 clk = ~clk;

    // ---------------- reference model ----------------
    function [9:0] ref_model;            // returns {cout_lo, cout_hi, sum[7:0]}
        input [7:0] fa, fb; input fc, fm;
        reg [4:0] lo, hi; reg [8:0] full;
        begin
            lo = fa[3:0] + fb[3:0] + fc;
            if (!fm) begin
                full = fa + fb + fc;
                ref_model = {lo[4], full[8], full[7:0]};
            end else begin
                hi = fa[7:4] + fb[7:4];
                ref_model = {lo[4], hi[4], hi[3:0], lo[3:0]};
            end
        end
    endfunction

    integer errors = 0, checks = 0, i, m, k, mk, crossings, blocked;
    reg [9:0] exp;

    task apply_and_check;
        input [7:0] ta, tb; input tc, tm; input [8*44-1:0] lbl;
        begin
            a = ta; b = tb; cin = tc; simd_mode = tm;
            $fdisplay(mk, "%0t %0t %0s", $time, $time + 10, lbl);
            #5;
            exp = ref_model(ta, tb, tc, tm);
            checks = checks + 1;
            if ({cout_lo, cout_hi, sum} !== exp) errors = errors + 1;
            $display("  %-36s mode=%b  a=%h b=%h cin=%b | exp sum=%h lo=%b hi=%b | got sum=%h lo=%b hi=%b | %s",
                     lbl, tm, ta, tb, tc, exp[7:0], exp[9], exp[8], sum, cout_lo, cout_hi,
                     ({cout_lo, cout_hi, sum} === exp) ? "PASS" : "FAIL");
            #5;
        end
    endtask

    // ---------------- registered scoreboard ----------------
    reg [9:0] exp_s1 = 0, exp_s2 = 0;
    integer   valid = 0;
    reg       reg_phase = 0;
    always @(posedge clk) begin
        exp_s2 <= rst ? 10'd0 : exp_s1;
        exp_s1 <= rst ? 10'd0 : ref_model(a_in, b_in, cin_in, mode_in);
        valid  <= rst ? 0 : valid + 1;
    end
    always @(negedge clk) begin
        if (reg_phase && valid >= 2) begin
            checks = checks + 1;
            if ({cout_lo_q, cout_hi_q, sum_q} !== exp_s2) begin
                errors = errors + 1;
                $display("REG FAIL t=%0t got lo=%b hi=%b sum=%h exp %h", $time,
                         cout_lo_q, cout_hi_q, sum_q, exp_s2);
            end
        end
    end

    initial begin
        $dumpfile("tb_simd_adder8.vcd");
        $dumpvars(0, tb_simd_adder8);
        mk = $fopen("markers_simd.txt", "w");

        $display("\nPhase 1: 8-bit mode (SIMD_MODE = 0)");
        apply_and_check(8'h00, 8'h00, 0, 0, "zero");
        apply_and_check(8'h0F, 8'h01, 0, 0, "carry crosses the nibble boundary");
        apply_and_check(8'h7F, 8'h01, 0, 0, "carry ripples to bit 7");
        apply_and_check(8'hFF, 8'h01, 0, 0, "8-bit overflow -> cout_hi");
        apply_and_check(8'hFF, 8'h00, 0, 0, "all propagate, cin = 0");
        apply_and_check(8'hFF, 8'h00, 1, 0, "critical: cin 0->1 through 8 bits");
        apply_and_check(8'hA5, 8'h5A, 1, 0, "alternating + cin");
        apply_and_check(8'h3C, 8'h47, 0, 0, "random mix");

        $display("\nPhase 2: dual 4-bit mode (SIMD_MODE = 1), same operands");
        apply_and_check(8'h0F, 8'h01, 0, 1, "lower carry blocked at boundary");
        apply_and_check(8'hFF, 8'h01, 0, 1, "lower overflows, upper unaffected");
        apply_and_check(8'hFF, 8'h00, 1, 1, "critical vector: CLA1 isolated");
        apply_and_check(8'h88, 8'h88, 0, 1, "both sub-words overflow");
        apply_and_check(8'h35, 8'h42, 1, 1, "INT4: 5+2+1 and 3+4");
        apply_and_check(8'hA5, 8'h5A, 1, 1, "alternating + cin");

        $display("\nPhase 3: SIMD_MODE toggled, operands fixed (a=FF, b=01, cin=0)");
        apply_and_check(8'hFF, 8'h01, 0, 0, "mode 0: FF+01 = 1_00");
        apply_and_check(8'hFF, 8'h01, 0, 1, "mode 1: F+1 = 1_0 | F+0 = 0_F");
        apply_and_check(8'hFF, 8'h01, 0, 0, "mode 0 again");

        $display("\nPhase 4: registered adder, mode and data change every cycle");
        @(negedge clk); rst = 1;
        @(negedge clk); @(negedge clk); rst = 0; reg_phase = 1;
        $fdisplay(mk, "REG_START %0t", $time);
        for (i = 0; i < 8; i = i + 1) begin
            case (i)
                0: begin a_in = 8'h0F; b_in = 8'h01; cin_in = 0; mode_in = 0; end
                1: begin a_in = 8'h0F; b_in = 8'h01; cin_in = 0; mode_in = 1; end
                2: begin a_in = 8'hFF; b_in = 8'h00; cin_in = 1; mode_in = 0; end
                3: begin a_in = 8'hFF; b_in = 8'h00; cin_in = 1; mode_in = 1; end
                4: begin a_in = 8'h35; b_in = 8'h42; cin_in = 1; mode_in = 1; end
                5: begin a_in = 8'h35; b_in = 8'h42; cin_in = 1; mode_in = 0; end
                6: begin a_in = 8'h88; b_in = 8'h88; cin_in = 0; mode_in = 1; end
                7: begin a_in = 8'h00; b_in = 8'h00; cin_in = 0; mode_in = 0; end
            endcase
            @(negedge clk);
        end
        repeat (2) @(negedge clk);
        reg_phase = 0;
        $fdisplay(mk, "REG_END %0t", $time);
        $display("  registered checks done (errors so far: %0d)", errors);

        // ---------------- Phase 5: exhaustive, both modes ----------------
        $dumpoff;
        for (m = 0; m < 2; m = m + 1) begin
            k = 0; crossings = 0; blocked = 0;
            simd_mode = m[0];
            for (i = 0; i < 131072; i = i + 1) begin
                {a, b, cin} = i[16:0];
                #1;
                exp = ref_model(a, b, cin, simd_mode);
                checks = checks + 1;
                if (cout_lo) begin
                    if (m == 0) crossings = crossings + 1;   // carry really crosses into CLA1
                    else        blocked   = blocked + 1;     // carry had to be blocked
                end
                if ({cout_lo, cout_hi, sum} !== exp) begin
                    errors = errors + 1; k = k + 1;
                    if (k <= 10) $display("EXH FAIL mode=%b a=%h b=%h cin=%b got lo=%b hi=%b sum=%h exp %h",
                                          simd_mode, a, b, cin, cout_lo, cout_hi, sum, exp);
                end
            end
            if (m == 0)
                $display("\nPhase 5: mode 0 exhaustive: 131072 / 131072 combinations, %0d failures (%0d with a carry crossing into CLA1)", k, crossings);
            else
                $display("Phase 5: mode 1 exhaustive: 131072 / 131072 combinations, %0d failures (%0d with a lower carry that had to be blocked)", k, blocked);
        end
        if (errors == 0) $display("\nTOTAL: %0d checks, 0 errors -> ALL PASSED\n", checks);
        else             $display("\nTOTAL: %0d checks, %0d errors -> FAILED\n", checks, errors);
        $fclose(mk);
        $finish;
    end
endmodule
