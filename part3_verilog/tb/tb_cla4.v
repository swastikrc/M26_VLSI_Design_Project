// ============================================================================
//  Testbench for the 4-bit CLA (cla4) and the registered Fig. 1(i) top (cla4_reg)
//
//  Reference model: {cout, sum} must equal a + b + cin (5-bit integer add).
//
//  Phase 1  directed vectors, combinational adder, 10 ns each (waveform)
//  Phase 2  registered adder: a new vector every clock cycle; a scoreboard
//           checks that each result appears exactly one cycle after capture
//  Phase 3  exhaustive: all 2^9 = 512 combinations of a, b, cin
// ============================================================================
`timescale 1ns / 1ps

module tb_cla4;
    // ---------------- combinational DUT ----------------
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;
    cla4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    // ---------------- registered DUT (Fig. 1(i)) ----------------
    reg        clk = 1'b0, rst = 1'b1;
    reg  [3:0] a_in = 4'b0, b_in = 4'b0;
    reg        cin_in = 1'b0;
    wire [3:0] sum_q;
    wire       cout_q;
    cla4_reg dut_r (.clk(clk), .rst(rst), .a_in(a_in), .b_in(b_in), .cin_in(cin_in),
                    .sum_q(sum_q), .cout_q(cout_q));
    always #5 clk = ~clk;                        // 10 ns clock period

    integer errors = 0, checks = 0, i, k, mk;
    reg [4:0] expected;

    // ---------------- directed vector table ----------------
    localparam N_DIR = 12;
    reg [3:0] va [0:N_DIR-1];
    reg [3:0] vb [0:N_DIR-1];
    reg       vc [0:N_DIR-1];
    reg [8*44-1:0] vlabel [0:N_DIR-1];
    initial begin
        va[0]=4'b0000; vb[0]=4'b0000; vc[0]=0; vlabel[0]="all zero";
        va[1]=4'b0000; vb[1]=4'b0000; vc[1]=1; vlabel[1]="carry-in only";
        va[2]=4'b0101; vb[2]=4'b0010; vc[2]=0; vlabel[2]="no carries (p only)";
        va[3]=4'b1111; vb[3]=4'b1111; vc[3]=0; vlabel[3]="all generate";
        va[4]=4'b1111; vb[4]=4'b1111; vc[4]=1; vlabel[4]="maximum: 15+15+1";
        va[5]=4'b0111; vb[5]=4'b0001; vc[5]=0; vlabel[5]="g0 carried through p1,p2";
        va[6]=4'b1000; vb[6]=4'b1000; vc[6]=0; vlabel[6]="g3 only: carry out";
        va[7]=4'b1010; vb[7]=4'b0101; vc[7]=0; vlabel[7]="alternating, all propagate";
        va[8]=4'b1010; vb[8]=4'b0101; vc[8]=1; vlabel[8]="alternating + cin";
        va[9]=4'b0110; vb[9]=4'b0011; vc[9]=1; vlabel[9]="mixed g/p/kill";
        va[10]=4'b1111; vb[10]=4'b0000; vc[10]=0; vlabel[10]="critical: A=1111 B=0000 C0=0";
        va[11]=4'b1111; vb[11]=4'b0000; vc[11]=1; vlabel[11]="critical: C0 0->1, S 1111->0000";
    end

    // ---------------- registered-adder scoreboard ----------------
    // exp_s1: result of the operands captured at the last edge (in the adder now)
    // exp_s2: result the output registers captured at the last edge
    reg  [4:0] exp_s1 = 0, exp_s2 = 0;
    integer    valid = 0;
    reg        reg_phase = 0;
    always @(posedge clk) begin
        exp_s2 <= rst ? 5'd0 : exp_s1;
        exp_s1 <= rst ? 5'd0 : (a_in + b_in + cin_in);
        valid  <= rst ? 0 : valid + 1;
    end
    always @(negedge clk) begin                  // outputs are stable mid-cycle
        if (reg_phase && valid >= 2) begin
            checks = checks + 1;
            if ({cout_q, sum_q} !== exp_s2) begin
                errors = errors + 1;
                $display("REG FAIL t=%0t: got cout=%b sum=%b expected %b", $time, cout_q, sum_q, exp_s2);
            end
        end
    end

    initial begin
        $dumpfile("tb_cla4.vcd");
        $dumpvars(0, tb_cla4);
        mk = $fopen("markers_cla4.txt", "w");

        // ---------------- Phase 1: directed vectors ----------------
        $display("\nPhase 1: directed vectors (combinational cla4)");
        $display("  %-34s   a     b   cin | expected  | cout sum  | result", "test");
        for (i = 0; i < N_DIR; i = i + 1) begin
            a = va[i]; b = vb[i]; cin = vc[i];
            $fdisplay(mk, "%0t %0t %0s", $time, $time + 10, vlabel[i]);
            #5;
            expected = a + b + cin;
            checks = checks + 1;
            if ({cout, sum} !== expected) errors = errors + 1;
            $display("  %-34s  %b  %b  %b  |  %b %b  |  %b  %b  | %s",
                     vlabel[i], a, b, cin, expected[4], expected[3:0], cout, sum,
                     ({cout, sum} === expected) ? "PASS" : "FAIL");
            #5;
        end

        // ---------------- Phase 2: registered adder ----------------
        $display("\nPhase 2: registered adder (Fig. 1(i)), one new vector per clock");
        @(negedge clk); rst = 1;
        @(negedge clk); @(negedge clk); rst = 0; reg_phase = 1;
        $fdisplay(mk, "REG_START %0t", $time);
        // inputs change on the falling edge, i.e. well before the next rising edge
        for (i = 0; i < 8; i = i + 1) begin
            case (i)
                0: begin a_in = 4'b1111; b_in = 4'b0000; cin_in = 0; end
                1: begin a_in = 4'b1111; b_in = 4'b0000; cin_in = 1; end   // critical vector
                2: begin a_in = 4'b1010; b_in = 4'b0101; cin_in = 1; end
                3: begin a_in = 4'b1111; b_in = 4'b1111; cin_in = 1; end
                4: begin a_in = 4'b0111; b_in = 4'b0001; cin_in = 0; end
                5: begin a_in = 4'b0011; b_in = 4'b0100; cin_in = 0; end
                6: begin a_in = 4'b1000; b_in = 4'b1000; cin_in = 0; end
                7: begin a_in = 4'b0000; b_in = 4'b0000; cin_in = 0; end
            endcase
            @(negedge clk);
        end
        repeat (2) @(negedge clk);
        reg_phase = 0;
        $fdisplay(mk, "REG_END %0t", $time);
        $display("  registered checks done (errors so far: %0d)", errors);

        // ---------------- Phase 3: exhaustive ----------------
        $dumpoff;
        k = 0;
        for (i = 0; i < 512; i = i + 1) begin
            {a, b, cin} = i[8:0];
            #1;
            expected = a + b + cin;
            checks = checks + 1;
            if ({cout, sum} !== expected) begin
                errors = errors + 1; k = k + 1;
                if (k <= 10) $display("EXH FAIL a=%b b=%b cin=%b got %b%b exp %b", a, b, cin, cout, sum, expected);
            end
        end
        $display("\nPhase 3: exhaustive, 512 / 512 combinations checked, %0d failures", k);
        if (errors == 0) $display("\nTOTAL: %0d checks, 0 errors -> ALL PASSED\n", checks);
        else             $display("\nTOTAL: %0d checks, %0d errors -> FAILED\n", checks, errors);
        $fclose(mk);
        $finish;
    end
endmodule
