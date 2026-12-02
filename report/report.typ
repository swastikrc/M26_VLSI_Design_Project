#set document(title: "VLSI Design Course Project")
#set page(paper: "a4", margin: (x: 1.9cm, y: 1.9cm), numbering: "1", header: [#set text(8pt, gray); VLSI Design course project, Monsoon 2026 #h(1fr) Swastik Roy Chowdhury, 2025102091])
#set text(font: "New Computer Modern", size: 10pt); #set par(justify: true); #set heading(numbering: "1.1"); #show heading.where(level: 1): it => { pagebreak(weak: true); it }
#show figure.caption: set text(8.5pt); #show figure: set block(breakable: false)
#align(center)[#v(3cm) #text(20pt, weight: "bold")[4-bit Carry Look-Ahead Adder and \ SIMD-Reconfigurable 8-bit Adder] #v(.4cm) #text(13pt)[VLSI Design Course Project, Monsoon 2026 \ IIIT Hyderabad (Instructor: Prof. Abhishek Srivastava)] #v(.6cm) #text(13pt)[*Swastik Roy Chowdhury* \ Roll No. 2025102091] #v(.4cm) #text(10pt)[Project files: #link("https://github.com/swastikrc/M26_VLSI_Design_Project")[`https://github.com/swastikrc/M26_VLSI_Design_Project`]] #v(.8cm)]
#align(center)[#figure(table(columns: (1fr, auto), align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Result (post-layout unless stated)*], [*Value*],
[Worst-case delay of the 4-bit CLA (schematic / post-layout)], [349.2 ps / 332.7 ps],
[Critical vector of item 9 (A=1111, B=0000, C0 0 to 1)], [257.4 ps],
[Minimum clock period, all test vectors correct (schematic / post-layout)], [640 ps / 630 ps],
[Maximum clock frequency (post-layout)], [1.59 GHz],
[Average power at that clock], [18.26 mW],
[Power-delay product], [6.08 pJ],
[SIMD adder: Cin to S7, gated / direct carry], [674.5 ps / 638.0 ps],
[SIMD delay penalty], [36.5 ps (5.7 %)],
[SIMD power penalty (8-bit mode)], [0.53 %],
[Layout: DRC errors / LVS], [0 / match, for every cell and all three chips],
[Verilog: CLA / SIMD adder], [533 and 262,170 checks, 0 errors]), caption: [Summary of results.])

]
*Scope.* All parts are covered: Parts I and II, and Part III questions 1 and 2. The FPGA experiment (Part III Q2) was done jointly in the lab with Aditya Narayan Gaur (2025102104).

#pagebreak()
#outline(depth: 2, indent: auto)

= Part I: 4-bit carry look-ahead adder
== Proposed structure (Q1)
The adder is a dual-rail static CMOS carry look-ahead adder [1]–[3], [7], [8] with three gate levels between the input and output registers. With $G_i = A_i B_i$, $T_i = A_i + B_i$ and $P_i = A_i xor B_i$:
- *Level 1:* $P_i$ and its complement, $C_1 = G_0 + T_0 C_0$, the pair terms $G_(10) = G_1 + T_1 G_0$, $T_(10) = T_1 T_0$, $G_(21)$, $T_(21)$, and for the top pair $G_(32) = G_3 + T_3 G_2$ and $K_(32) = G_3 + T_3 T_2$.
- *Level 2:* $C_2 = G_(10) + T_(10) C_0$ and $C_3 = G_(21) + T_(21) C_1$, each one complex gate.
- *Level 3:* $S_i = C_i ? overline(P_i) : P_i$ and $C_4 = C_2 ? K_(32) : G_(32)$, with transmission-gate multiplexers.

Every signal exists in both polarities, each made by its own gate. The complements of A, B and C0 come from twin input flip-flops, so there is no inverter on the critical path, and both select lines of a multiplexer arrive together. $T_i$ can replace $P_i$ in the carries because $G_i + T_i X = G_i + P_i X$ for any $X$ (they differ only when $A_i = B_i = 1$, where $G_i = 1$). No stack is taller than three transistors, where a fully expanded $C_4$ would need five. Grouping bits in pairs follows the usual block (group) generate and propagate formulation of look-ahead adders [1], [11], [12]; selecting $C_4$ between two precomputed values is the carry-select idea [9]. The longest chains are $C_0 -> C_2 -> C_4$ and $C_0 -> C_1 -> C_3 -> S_3$.

#figure(image("figures/block.png", width: 100%), caption: [Structure of the registered adder. Every carry and P/G signal exists in both polarities.])

== Design details: topology and sizing (Q2)
All devices have $L_n = L_p = 0.18$ µm $= 2 lambda$, $V_(D D) = 1.8$ V. Sizing follows the logical-effort reasoning of [13]: wider series stacks, and small gates where a signal only acts as a load. Series stacks are widened; the pair generate gates are largest because every slow path passes through them; level-2 gates and multiplexers are kept small because they load the slowest signals.

#figure(table(columns: 5, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Block*], [*Function*], [*Wn (µm)*], [*Wp (µm)*], [*Devices*],
[xorg], [P, P-bar], [2.7], [5.4], [8],
[mir1], [C1, C1-bar (mirror)], [2.7], [4.5], [10],
[ggen8 / gcomp], [pair generate, each rail], [3.6], [7.2], [12],
[gcomp32 / kcomp], [G32, K32], [3.6], [5.4], [12],
[oai22\_8 / tcomp], [pair propagate, each rail], [2.7], [4.5], [8],
[oai21d / aoi21d], [C2, C3, each rail], [2.7], [5.4], [6],
[tgmx], [sum and C4 multiplexer], [1.35], [2.7], [4],
[dffin], [input flip-flop (output inverter)], [10.8], [21.6], [11],
[dffout], [output flip-flop (first stage / inverter)], [1.8 / 1.8], [7.2 / 3.6], [11],
[clkbuf], [two-stage clock buffer], [1.8, 16.2], [3.6, 32.4], [4]), caption: [Blocks and transistor widths. Device counts are before finger folding. Full circuit: 18 dffin, 5 dffout, 9 inverters, 1 clkbuf and the adder.])

#figure(image("figures/sch_gates.png", width: 92%), caption: [Transistor-level schematics of the static gates (widths in µm); the mirror carry gate follows [6]. Pull-up and pull-down are drawn as in the netlist.])

#figure(image("figures/sch_dff.png", width: 100%), caption: [TSPC flip-flop (true single-phase clock, after Yuan and Svensson [10]). It uses a single clock phase, so there is no clk / clk-bar skew. Storage is dynamic, so it needs a running clock.])

#figure(image("figures/sch_tg.png", width: 92%), caption: [Transmission-gate multiplexer [1], [6] and, for Part II, the carry-gating cell.])

== Functional simulation of each block (Q3)
Every block, including the input inverter and the clock buffer, was simulated in NGSPICE [15] with the given BSIM3v3 model [17], schematic and extracted layout side by side. Logic gates drive the specified $20 lambda \/ 10 lambda$ inverter; the clock buffer drives 0.74 pF (the gate load of 23 flip-flops plus the extracted clock wire). Every block was taken through every ordered pair of input vectors (the transition count is in the Q5 table), and the output was compared with the Boolean function: *0 errors in schematic and in extracted layout, for every block*. Plots show one pass over all input vectors. All waveforms in this report are screenshots of the NGSPICE plot window (X11), taken when the decks in `part1_cla4/sim` and `part2_simd/sim` were run; the title bar shows the `set curplottitle` string (name, roll number, question). Measured values are printed in the strip below each plot. Layout pictures are screenshots of the MAGIC window, Verilog waveforms of GTKWave.

#figure(image("figures/ng_q3_xorg_0.png", width: 78%), caption: [Propagate gate.])

#figure(image("figures/ng_q3_ggen8_0.png", width: 78%), caption: [Pair generate gate (inverted output).])

#figure(image("figures/ng_q3_tcomp_0.png", width: 78%), caption: [Pair propagate gate.])

#figure(image("figures/ng_q3_kcomp_0.png", width: 78%), caption: [K32 gate.])

#figure(image("figures/ng_q3_gcomp_0.png", width: 78%), caption: [Pair generate gate from complements (G10, G21).])

#figure(image("figures/ng_q3_gcomp32_0.png", width: 78%), caption: [G32 gate.])

#figure(image("figures/ng_q3_oai22_8_0.png", width: 78%), caption: [Pair propagate gate, inverted rail.])

#figure(image("figures/ng_q3_mir1_0.png", width: 78%), caption: [Mirror carry gate, $overline(C_1)$.])

#figure(image("figures/ng_q3_oai21d_0.png", width: 78%), caption: [Level-2 carry gate OAI21.])

#figure(image("figures/ng_q3_aoi21d_0.png", width: 78%), caption: [Level-2 complement carry gate AOI21.])

#figure(image("figures/ng_q3_tgmx_0.png", width: 78%), caption: [Sum / C4 multiplexer.])

#figure(image("figures/ng_q3_invx1_0.png", width: 78%), caption: [Inverter in front of each complement-rail input flip-flop.])

#figure(image("figures/ng_q3_clkbuf_0.png", width: 78%), caption: [Clock buffer driving the clock load of the whole chip.])

#figure(image("figures/ng_q3_dff_0.png", width: 78%), caption: [Both flip-flops: Q takes the value of D at each rising clock edge (dotted).])

== Flip-flop setup time, hold time and clock-to-Q (Q4)
Clock and data edges are 50 ps. Load: 100 fF for dffin (the order of the adder input load), the $20 lambda \/ 10 lambda$ inverter for dffout. Setup (hold) time is the smallest D-before-clock (D-after-clock) interval for which the value is captured correctly and clock-to-Q is at most 10 % above its nominal value, found by bisection to 0.5 ps. All points are 50 % crossings.

#figure(table(columns: 8, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Flip-flop*], [*D edge*], [*tcq sch (ps)*], [*tcq layout*], [*tsetup sch*], [*tsetup layout*], [*thold sch*], [*thold layout*],
[dffin], [0 to 1], [160.6], [160.5], [5.1], [11.3], [-66.5], [-63.4],
[dffin], [1 to 0], [159.5], [151.9], [93.4], [94.9], [43.0], [37.7],
[dffout], [0 to 1], [76.0], [80.9], [5.1], [8.6], [-41.4], [-44.0],
[dffout], [1 to 0], [150.1], [158.2], [61.7], [66.0], [25.0], [25.4]), caption: [Flip-flop timing, schematic and extracted layout. A negative hold time means D may change before the clock edge.])

The falling D edge is the critical one: node x must charge through two series pMOS before the clock rises. The worst values of the output flip-flop (layout), $t_"setup"$ = 66.0 ps and $t_"hold"$ = 25.4 ps, are used in Q10.

#figure(image("figures/ng_q4_dffout_setup_0.png", width: 80%), caption: [Setup-time sweep of the output flip-flop (extracted layout): seven copies, D falling progressively closer to the clock edge. Q is late once D arrives less than the setup time before the edge, and does not switch at all for the last one.])

#figure(image("figures/ng_q4_dffin_setup_0.png", width: 80%), caption: [The same sweep for the input flip-flop.])

== Layout of each block and post-layout comparison (Q5)
Layouts use `SCN6M_DEEP.09.tech27` (MOSIS scalable CMOS rules [16]) in MAGIC [14]. They were produced with a layout generator (scripts in `tools/`): for each netlist cell it folds wide devices, orders the transistors for maximum diffusion sharing, places poly contacts and routes metal1 and metal2; the result is a normal `.mag` file. Every cell has a height of $189 lambda$ (17.01 µm), metal1 supply rails with well and substrate taps, and its pins on a $9 lambda$ grid. Each cell was checked with MAGIC DRC (*0 errors*), extracted, and compared with the schematic device by device (*LVS match*).

#figure(image("figures/mag_cells_a.png", width: 100%), caption: [Cell layouts in MAGIC (1).])

#figure(image("figures/mag_cells_b.png", width: 100%), caption: [Cell layouts in MAGIC (2).])

#figure(image("figures/mag_cells_c.png", width: 100%), caption: [Flip-flops and clock buffer in MAGIC.])

#figure(table(columns: 8, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Block*], [*Transitions*], [*Errors sch / lay*], [*sch rise (ps)*], [*sch fall*], [*layout rise*], [*layout fall*], [*change (worst)*],
[xorg], [24], [0 / 0], [97.5], [77.0], [86.9], [68.2], [-10.9 %],
[mir1], [112], [0 / 0], [107.5], [82.2], [101.9], [77.2], [-5.2 %],
[ggen8], [480], [0 / 0], [172.4], [162.3], [158.9], [149.6], [-7.8 %],
[gcomp], [480], [0 / 0], [240.3], [158.7], [217.8], [142.7], [-9.4 %],
[kcomp], [480], [0 / 0], [169.8], [173.2], [151.0], [154.5], [-10.8 %],
[oai22\_8], [480], [0 / 0], [124.9], [98.5], [113.4], [88.0], [-9.2 %],
[tcomp], [480], [0 / 0], [129.2], [99.4], [114.8], [91.2], [-11.1 %],
[oai21d], [112], [0 / 0], [90.2], [81.9], [83.6], [75.3], [-7.3 %],
[aoi21d], [112], [0 / 0], [85.4], [78.5], [80.1], [74.8], [-6.2 %],
[tgmx], [112], [0 / 0], [33.5], [34.1], [32.5], [32.9], [-3.5 %],
[invx1], [4], [0 / 0], [37.0], [33.1], [38.8], [34.7], [+4.8 %],
[gcomp32], [480], [0 / 0], [281.0], [126.5], [253.8], [114.4], [-9.7 %],
[clkbuf (0.74 pF)], [4], [0 / 0], [302.3], [306.8], [291.1], [303.4], [-1.1 %]), caption: [Worst input-to-output delay of each block over all input transitions, 50 ps input edges, $20 lambda \/ 10 lambda$ inverter load (clock buffer: 0.74 pF).])

*Stick diagrams.* The diagrams below are generated from the cell layouts themselves, so they show the actual transistor order, the shared diffusions and the contacts of each cell. nMOS and pMOS rows have the same gate order, so every input is one straight poly line (Euler path); a break in a diffusion strip is a place where no common node exists. The wiring is drawn topologically: vertical lines are metal1, horizontal lines metal2.

#figure(image("figures/stick_a.png", width: 100%), caption: [Stick diagrams (1). X: diffusion contact; square: poly contact; dot: connection.])

#figure(image("figures/stick_b.png", width: 100%), caption: [Stick diagrams (2).])

#figure(image("figures/stick_c.png", width: 100%), caption: [Stick diagrams (3): flip-flops, clock buffer and the Part II cells.])

*Why most extracted cells are slightly faster than the schematic.* The schematic assigns every transistor its own $5 lambda$-long source and drain. In the layout neighbouring transistors share diffusions: over the whole chip the drawn device diffusion is $75.9 times 10^3 thin lambda^2$ (n) and $124.8 times 10^3 thin lambda^2$ (p), against $107.0 times 10^3$ and $169.4 times 10^3$ assumed in the schematic, about 29 % less. Within these compact cells that saving outweighs the added wire capacitance; Q8 separates the two effects by simulation.

*Extraction method.* Wiring and coupling capacitance are extracted with the TSMC 0.18 µm extraction style of the technology file. The `ext2spice` of the installed MAGIC build (8.3.590) rejects the transistor records of its own `.ext` file and would write a netlist without transistors, so the `.ext` file is converted to SPICE by `tools/extspice.py`; LVS on the converted netlist confirms that every transistor and connection is present. Wire resistance is not extracted: post-layout results include parasitic capacitance only.

== Full circuit: schematic simulation (Q6)
The circuit of Fig. 1(i) is the netlist `cla4_registered_v11.cir` (`part1_cla4/netlist`). Delay is measured from the last input-register output (A, B, C0) to cross 50 % to the last 50 % crossing of the output, at T = 1.0 ns. The vector set has 2566 cycles: all 512 vectors in counting order, then for each vector $v$ the transitions $overline(v) -> v$, $v -> 0$, $0 -> v$, plus the A/B/C0 = 1110/1111/1 to 1111/0000/0 transition. All results were correct, including the registered outputs.

#figure(table(columns: 4, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Output*], [*Worst delay (ps)*], [*Transition A/B/C0*], [*Edge*],
[S0], [204.9], [0000/0001/0 to 0000/0000/0], [HL],
[S1], [239.4], [1111/1110/1 to 0000/0000/1], [HL],
[S2], [340.3], [0000/0000/0 to 1101/1111/0], [LH],
[S3], [329.8], [0000/0000/0 to 0011/0110/0], [LH],
[C4], [349.2], [1110/1111/1 to 1111/0000/0], [HL]), caption: [Schematic: worst delay of each output. The adder worst case is 349.2 ps.])

*Maximum clock.* The period was reduced in 10 ps steps on the 220 most critical vectors (errors: 590 ps: 188, 600 ps: 69, 610 ps: 11, 620 ps: 3, 630 ps: 1, 640 ps: 0, 650 ps: 0, 660 ps: 0); the first error-free period was then confirmed on the full 2566-vector set. A cycle counts as correct only if every registered output is the right value and a valid logic level (below 0.36 V or above 1.44 V). Schematic: *T = 640 ps, 1.56 GHz*. (The mid-evaluation quoted 630 ps; this test is stricter, and one critical transition fails it at 630 ps.)

#figure(image("figures/ng_q6_fullcircuit_schematic_0.png", width: 80%), caption: [Schematic, full circuit at its minimum period: internal clock, input register outputs A0, B0, C0 and adder outputs S0 and C4.])

#figure(image("figures/ng_q6_fullcircuit_schematic_1.png", width: 80%), caption: [Schematic, the same run: registered outputs QS0 to QS3 and QCOUT, one cycle after the operands.])

#figure(image("figures/ng_q6_critical_schematic_0.png", width: 78%), caption: [Schematic, item-9 vector: A=1111, B=0000, C0 rising.])

== Floor plan (Q7)
The chip has four abutted rows. Alternate rows are flipped so that neighbours share supply rails. The CLA core fills the middle two rows; input and output registers surround it, so no register is far from its gate.
- *Vertical pitch:* row (cell) pitch $189 lambda$ = 17.01 µm.
- *Horizontal pitch:* pin and routing grid $9 lambda$ = 0.81 µm (via $5 lambda$ + spacing $4 lambda$), used in both directions; cell widths are multiples of $9 lambda$. In the regular register rows the flip-flop pitch is $99 lambda$ = 8.91 µm (dffin) and $81 lambda$ = 7.29 µm (dffout). Contacted poly pitch inside cells is $8 lambda$ = 0.72 µm.
- *Layers:* metal1 rails and cell wiring, metal2 cell wiring, metal3 vertical, metal4 horizontal, metal5 vertical routing.
- *Size:* core 702 x 378 $lambda$ = 63.2 x 34.0 µm; cell area of the chip 1026 x 756 $lambda$ = 92.3 x 68.0 µm, 103.1 x 68.0 µm with supply straps.

#figure(image("figures/cla4_chip_floorplan.png", width: 100%), caption: [Floor plan of the registered 4-bit adder, drawn from the actual placement, with the pitches of the regular structure.])

== Layout of the complete circuit and comparison (Q8)
The complete layout has 641 transistor fingers and 2211 µm of metal3 to metal5 wire. MAGIC DRC reports *0 errors* for the hierarchical cell and for its flattened copy. The extracted netlist matches the schematic (*LVS match*: 507 devices after merging fingers, all bulks on the right rail). The same 2566-vector test was repeated on the extracted netlist (`cla4_chip_post.spice`) with *0 errors*.

#figure(image("figures/mag_cla4_core.png", width: 100%), caption: [CLA core in MAGIC.])

#figure(image("figures/mag_cla4_chip.png", width: 100%), caption: [Complete layout of the registered 4-bit adder in MAGIC.])

#figure(image("figures/ng_q10_fullcircuit_postlayout_0.png", width: 80%), caption: [Post-layout (extracted netlist), full circuit at its minimum period: clock, A0, B0, C0, S0, C4.])

#figure(image("figures/ng_q10_fullcircuit_postlayout_1.png", width: 80%), caption: [Post-layout, the same run: registered outputs.])

#figure(table(columns: 4, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Quantity*], [*Schematic*], [*Post-layout*], [*Change*],
[Worst delay S0 (ps)], [204.9], [205.4], [+0.3 %],
[Worst delay S1 (ps)], [239.4], [240.1], [+0.3 %],
[Worst delay S2 (ps)], [340.3], [327.7], [-3.7 %],
[Worst delay S3 (ps)], [329.8], [314.5], [-4.6 %],
[Worst delay C4 (ps)], [349.2], [332.7], [-4.7 %],
[*Worst delay of the adder (ps)*], [349.2], [332.7], [-4.7 %],
[Item-9 vector, C0 rising (ps)], [265.4], [257.4], [-3.0 %],
[Latest output after clock edge (ps)], [551.5], [537.0], [-2.6 %],
[Minimum period (ps)], [640], [630], [-1.6 %],
[Maximum clock (GHz)], [1.56], [1.59], [+1.6 %],
[dffout setup / hold (ps)], [61.7 / 25.0], [66.0 / 25.4], [],
[Power at 640 ps (mW)], [17.83], [18.06], [+1.3 %],
[Power at 1 GHz (mW)], [12.26], [12.33], [+0.5 %],
[Test errors at 1.0 ns], [0 of 2566], [0 of 2566], []), caption: [Schematic against post-layout.])

*Why the two are so close.* The extracted netlist was simulated a second time with all its wiring and coupling capacitors removed. This keeps the real (shared) diffusions but no wires, and so separates the two effects. Worst transition of each output, T = 1 ns, 0 errors in all three runs. Wiring and coupling capacitance on signal nets totals 0.505 pF; the largest is the clock net, 56.6 fF.

#figure(table(columns: 6, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Output*], [*Schematic (ps)*], [*Layout without wire C*], [*Full layout*], [*Diffusion sharing*], [*Wiring*],
[S0], [205.1], [190.0], [205.6], [-7.4 %], [+7.6 %],
[S1], [239.3], [222.6], [240.0], [-7.0 %], [+7.3 %],
[S2], [339.9], [310.8], [327.1], [-8.5 %], [+4.8 %],
[S3], [331.8], [301.5], [316.0], [-9.1 %], [+4.4 %],
[C4], [348.9], [315.4], [332.5], [-9.6 %], [+4.9 %]), caption: [Diffusion sharing alone makes the adder 7 to 10 % faster; the wiring adds back 4 to 8 %. The two nearly cancel, which is why schematic and post-layout results are close.])

== Critical path delay, post-layout (Q9)
With A = 1111 and B = 0000 all $P_i$, $G_i$ and $T_i$ are constant; only C0 changes, so each output is set by the carry path. Delay is from the 50 % point of C0 to the 50 % point of each output, for both edges of C0.

#figure(table(columns: 7, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*C0 edge*], [*S0*], [*S1*], [*S2*], [*S3*], [*C4*], [*Maximum (ps)*],
[0 to 1], [59.2 (HL)], [175.0 (HL)], [158.3 (HL)], [257.4 (HL)], [162.2 (LH)], [*257.4*],
[1 to 0], [93.7 (LH)], [233.5 (LH)], [212.3 (LH)], [304.7 (LH)], [176.2 (HL)], [*304.7*]), caption: [Item-9 vector, post-layout, with the direction of each output edge.])

#figure(image("figures/ng_q9_critical_postlayout_0.png", width: 78%), caption: [Post-layout, C0 rising: S goes 1111 to 0000, C4 rises. S3 is slowest (C0, C1, C3, S3).])

#figure(image("figures/ng_q9_critical_postlayout_1.png", width: 78%), caption: [Post-layout, C0 falling: the slowest edge of this vector pair.])

The example vector is not the worst one for this structure. Over the 2566-vector set the worst post-layout transition is A/B/C0 = 1110/1111/1 to 1111/0000/0, output C4 (HL), because level 1 (the pair terms), and not only the carry path, has to switch. *$t_("pd,max")$ = 332.7 ps* is used below. (The set does not contain all 512 x 511 transitions; it contains all single transitions listed in Q6.)

== Maximum clock frequency, post-layout (Q10)
Formula of the project document, with the output flip-flop values of Q4:
$ f_max = 1 / (t_("pd,max") + t_"setup" + t_"hold") = 1 / (332.7 + 66.0 + 25.4 "ps") = 1 / (424.1 "ps") = 2.36 "GHz" $
This expression has no clock-to-Q term, which the registered circuit needs: the physical condition is $T >= t_(c q) + t_("pd") + t_"setup"$. The latest output settles 537 ps after the clock edge (this contains $t_(c q)$), and adding the setup time gives 603 ps. Direct simulation of the extracted netlist (errors on the 228 most critical vectors: 590 ps: 82, 600 ps: 32, 610 ps: 3, 620 ps: 1, 630 ps: 0, 640 ps: 0, 650 ps: 0, 660 ps: 0) and confirmation on the full set give
$ T_min = 630 "ps", quad f_max = bold(1.59 "GHz") quad "(all" 2566 "vectors correct)." $
The frequency at which the circuit *operates reliably* is this simulated value. The waveform at this clock is in Q8. At this speed the internal clock does not swing fully to the rails, because one 32.4/16.2 µm buffer drives 23 flip-flops (0.74 pF): its delay is about 300 ps (Q5 table). A larger or tapered clock buffer is the first improvement to make.

== Power analysis, post-layout (Q11)
$P_"avg" = V_(D D) / T integral I_(V D D) dif t$ over 100 cycles of random vectors (seed 2026), with all registers, the clock buffer and the load inverters on $V_(D D)$.

#figure(table(columns: 2, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Condition (post-layout)*], [*Power (mW)*],
[Random vectors at 1.59 GHz], [*18.26*],
[Item-9 vector, C0 toggling every cycle, same clock], [11.53],
[Constant data (clock network and flip-flops only), same clock], [7.92],
[Random vectors at 1 GHz], [12.33]), caption: [Average power of the registered adder.])

$ "PDP" = P_"avg" times t_("pd,max") = 18.26 "mW" times 332.7 "ps" = bold(6.08 "pJ") $
The mid-evaluation figure of 12.1 mW was for counting-order vectors, in which few bits change per cycle; random vectors switch about half of the inputs. 43 % of the power is spent even with constant data, the cost of 23 dynamic flip-flops and the dual-rail registers.

= Part II: SIMD-reconfigurable 8-bit adder
== Netlist and layout (Q1)
A SIMD (sub-word parallel) adder splits one wide datapath into narrower independent lanes by cutting the carry chain at lane boundaries, as in multimedia instruction-set extensions [5], [18], [19]. Two instances of the 4-bit CLA core of Part I, unchanged, form the adder. CLA0 takes bits 3:0 and CLA1 bits 7:4. Because the core needs its carry-in in both polarities, the link between them must deliver `cin1` and `cin1n`. Inputs (with complements), the mode bit and the outputs are registered as in Part I.
- *SIMD\_MODE = 0:* `cin1` = C4, one 8-bit addition.
- *SIMD\_MODE = 1:* `cin1` = 0, `cin1n` = 1, two independent 4-bit additions.

The baseline has the same two cores and registers, but C4 is wired directly to the `c0` input of CLA1; only `cin1n` is made, by one inverter (cell `cdir`, 5.4/2.7 µm).

#figure(image("figures/mag_simd8_chip.png", width: 100%), caption: [SIMD adder layout in MAGIC: 1270 transistor fingers, DRC 0, LVS match.])

#figure(image("figures/mag_base8_chip.png", width: 100%), caption: [Baseline 8-bit CLA layout in MAGIC: 1246 transistor fingers, DRC 0, LVS match.])

== Carry-gating cell (Q2)
`cin1n` = NAND(C4, mode-bar) and `cin1` = NOT(`cin1n`), in static CMOS (schematic in Part I Q2). One small NAND replaces the direct load of C4, and both rails follow from it. The mode bit is stored in inverted form, so no inverter is needed after its flip-flop. The sizes (NAND n 3.6 / p 5.4, inverter n 3.6 / p 7.2 µm) were chosen in schematic from five candidates to balance the two edges of S7.

#block(fill: rgb("f6f6f6"), inset: 6pt, radius: 2pt, width: 100%)[#set text(size: 7pt)
````
* Part II carry-gating cell and baseline connection (W as shown, L = 0.18 um)
* cgate: cinn = NAND(c4, mode_bar), cin = NOT cinn   -> both rails of CLA1's carry-in
*   SIMD_MODE = 0 (mode_bar = 1): cin = c4   ;   SIMD_MODE = 1 (mode_bar = 0): cin = 0, cinn = 1
.subckt cgate c4 mn cin cinn vdd vss
XN1 cinn c4 m vss nch w=3.6u
XN2 m mn vss vss nch w=3.6u
XP1 cinn c4 vdd vdd pch w=5.4u
XP2 cinn mn vdd vdd pch w=5.4u
XIV cinn cin vdd vss inv wp=7.2u wn=3.6u
.ends cgate
* cdir: baseline 8-bit CLA, c4 wired directly to CLA1's c0; only the complement rail needs an inverter
.subckt cdir c4 cinn vdd vss
XIV c4 cinn vdd vss inv wp=5.4u wn=2.7u
.ends cdir
````]

#figure(image("figures/mag_cells_gate.png", width: 62%), caption: [Layouts of the carry-gating cell and of the baseline inverter cell in MAGIC. DRC 0, LVS match.])

#figure(table(columns: 6, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Cell, output (40 fF load)*], [*Errors sch / layout*], [*sch rise (ps)*], [*sch fall*], [*layout rise*], [*layout fall*],
[cgate, cin1n], [0 / 0], [88.4], [98.4], [86.3], [96.2],
[cgate, cin1], [0 / 0], [169.4], [151.3], [168.2], [150.1],
[cdir (baseline), cin1n], [0 / 0], [53.8], [50.5], [54.9], [51.5]), caption: [Carry-gating cell and baseline inverter on their own: all input transitions, schematic and extracted layout. In the adder the real load is CLA1, measured in Q3 and Q4.])

#figure(image("figures/ng_q2_cgate_0.png", width: 82%), caption: [Carry-gating cell: cin1 follows C4 only when mode-bar = 1 (SIMD\_MODE = 0); cin1n is its complement.])

== Post-layout worst-case delay in both modes (Q3)
Both chips were simulated from their extracted netlists, with $20 lambda \/ 10 lambda$ inverters on every sum bit. The test set has 569 vectors for mode 0 (531 for mode 1): the critical vector, the worst 4-bit transitions of Part I combined with propagate, generate and kill patterns in the other half, complementary propagate patterns with Cin toggling, and random vectors. It is not exhaustive. All results at 1.4 ns were correct (errors: baseline 0, mode 0 0, mode 1 0).

#figure(table(columns: 4, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Post-layout*], [*Baseline*], [*SIMD mode 0*], [*SIMD mode 1*],
[Worst delay over the test set (ps)], [815.4], [849.7], [383.2],
[Output], [S7], [S7], [C4],
[Transition (A+B+Cin, hex)], [FE+0F+1 to FF+00+0], [F0+F0+0 to 01+FF+0], [FF+FF+1 to FF+00+0],
[Latest output after clock (ps)], [1013.9], [1053.9], [573.7],
[Minimum period, full set correct (ps)], [1120], [1160], [640],
[Maximum clock (GHz)], [0.893], [0.862], [1.563]), caption: [Worst-case delay and clock of the 8-bit adders. At the period shown both the full test set and a sequence of the most critical transitions are error-free. Search step 20 ps (baseline, mode 0) and 10 to 20 ps (mode 1).])

In mode 1 the carry chain is cut, so the delay falls close to that of a single 4-bit CLA (in mode 1 the slowest output is C4, which here also drives the gating cell) and the clock can be nearly twice as fast. Changing SIMD\_MODE between cycles (120 random cycles) gives 0 errors at T = 1.16 ns, 0 errors at T = 1.40 ns.

#figure(image("figures/ng_q4a_simd_mode1_postlayout_0.png", width: 78%), caption: [Mode 1 with the critical vector: C4 rises but cin1 stays 0, so S4 to S7 and C8 do not change.])

== Penalty of the carry gate (Q4)
=== Delay penalty
Vector A = 0xFF, B = 0x00, Cin 0 to 1, delay from Cin (50 %) to S7 (50 %).

#figure(table(columns: 6, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Cin edge*], [*Netlist*], [*Baseline (ps)*], [*SIMD mode 0 (ps)*], [*Penalty (ps)*], [*Penalty (%)*],
[0 to 1], [post-layout], [*638.0*], [*674.5*], [*+36.5*], [*+5.72*],
[1 to 0], [post-layout], [657.5], [684.8], [+27.3], [+4.16],
[0 to 1], [schematic], [642.6], [681.4], [+38.8], [+6.04],
[1 to 0], [schematic], [662.0], [692.9], [+30.9], [+4.67]), caption: [Delay penalty of the gating cell. The first row is the case defined in the project document.])

#figure(image("figures/ng_q4a_base_mode0_postlayout_0.png", width: 78%), caption: [Critical vector, post-layout, baseline (direct carry).])

#figure(image("figures/ng_q4a_simd_mode0_postlayout_0.png", width: 78%), caption: [Critical vector, post-layout, SIMD adder in mode 0. C4 itself is faster than in the baseline because the NAND is a lighter load than the direct connection; this recovers part of the two added gate delays.])

Over the whole test set the worst delays are 815.4 ps (baseline) and 849.7 ps (mode 0), a difference of +34.4 ps (+4.2 %). 

=== Power penalty
Average power over 10 clock cycles, from the same ten vectors in the same order for all three cases (A, B, Cin: 5A+A5+0, FF+00+1, 3C+47+0, FF+01+0, 88+88+1, 0F+01+0, A5+5A+1, 7F+01+0, C3+99+1, 10+EF+0), at the highest clock at which all three operate correctly, T = 1160 ps (0.862 GHz).

#figure(table(columns: 4, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [**], [*Baseline*], [*SIMD mode 0*], [*SIMD mode 1*],
[Power at T = 1160 ps (mW)], [20.771], [20.880], [20.579],
[Relative to baseline], [], [+0.53 %], [-0.92 %],
[Power at T = 2 ns (mW)], [12.085], [12.150], [11.977]), caption: [Average power, identical switching activity.])

*Power penalty in 8-bit mode: +0.53 %.* It contains the gating cell and also the mode flip-flop with its inverter, which the baseline does not need. In mode 1 the inter-block carry does not switch CLA1, so the power is lower than in mode 0.

=== Energy-delay product
$"EDP" = P_"avg" times t_("pd")^2$, with the critical-vector delay of Q4(a) (mode 1: slowest output that responds to Cin).

#figure(table(columns: 4, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [**], [*Baseline*], [*SIMD mode 0*], [*SIMD mode 1*],
[Power (mW)], [20.771], [20.880], [20.579],
[Delay (ps)], [638.0], [674.5], [254.9],
[EDP ($10^(-21)$ J s)], [8.45], [9.50], [1.34],
[Relative to baseline], [], [+12.4 %], [-84.2 %],
[Worst delay over the test set (ps)], [815.4], [849.7], [383.2],
[EDP with that delay ($10^(-21)$ J s)], [13.81], [15.08], [3.02]), caption: [Energy-delay product, post-layout. Upper rows: critical vector of Q4(a), as asked; lower rows: worst transition of the Q3 test set.])

*Trade-off.* Reconfigurability costs 36.5 ps (5.7 %) of delay on the critical vector, +0.5 % of power and +12.4 % of EDP in 8-bit mode. In return, mode 1 gives two independent 4-bit results per cycle at a clock close to that of a single 4-bit CLA.

= Part III: Verilog
== Behavioural description and verification (Q1)
`cla4.v` follows Fig. 1(ii): P/G block, look-ahead block with every carry expanded from $p$, $g$ and $c_0$, and sum block. `simd_adder8.v` uses two `cla4` instances and a gating block (`cin1 = simd_mode ? 0 : c4_lo`). Registered versions follow Fig. 1(i). The sources are in `part3_verilog/src`. Simulation: Icarus Verilog [20]; waveforms: GTKWave [21]. Verilog style follows [4].

*Test vectors.* The reference model is integer addition; every check is automatic.
- *4-bit CLA:* 12 directed vectors (no carry, all generate, maximum 15+15+1, $g_0$ carried through $p_1$ and $p_2$, $g_3$ only, all propagate with and without carry-in, mixed, and the critical vector), a registered phase with a new vector every clock, and all 512 input combinations. *533 checks, 0 errors.*
- *SIMD adder:* directed vectors in 8-bit mode, the same operands in dual 4-bit mode to show that the carry is blocked, SIMD\_MODE toggled with fixed operands, a registered phase in which mode and data change together, and all 131,072 input combinations in each mode (65,536 of them with a carry at the nibble boundary in each mode). *262,170 checks, 0 errors.*

#figure(image("figures/v_cla4_comb_gtkw.png", width: 100%), caption: [GTKWave, 4-bit CLA, 12 directed vectors of 10 ns each (buses in hexadecimal): all zero, carry-in only, 5+2, F+F, F+F+1, 7+1, 8+8, A+5, A+5+1, 6+3+1, F+0, F+0+1. The testbench updates expected 5 ns into each vector, when it checks the result, so expected changes half a slot after the inputs. sum and cout always equal expected; errors stays 0.])

#figure(image("figures/v_cla4_reg_gtkw.png", width: 100%), caption: [Registered 4-bit CLA: result two clock edges after the operands are applied (input and output registers); it equals exp\_s2.])

#figure(image("figures/v_simd_comb_gtkw.png", width: 100%), caption: [SIMD adder. 0 to 80 ns mode 0; 80 to 140 ns mode 1: 0F+01 gives 00 and FF+01 gives F0, the carry is blocked; 140 to 170 ns only the mode toggles.])

#figure(image("figures/v_simd_reg_gtkw.png", width: 100%), caption: [Registered SIMD adder: the mode is registered with the data, so it always applies to the operands of the same edge.])

Output of the 4-bit testbench:
#block(fill: rgb("f6f6f6"), inset: 6pt, radius: 2pt, width: 100%)[#set text(size: 6.6pt)
````
VCD info: dumpfile tb_cla4.vcd opened for output.

Phase 1: directed vectors (combinational cla4)
  test                                 a     b   cin | expected  | cout sum  | result
  all zero                            0000  0000  0  |  0 0000  |  0  0000  | PASS
  carry-in only                       0000  0000  1  |  0 0001  |  0  0001  | PASS
  no carries (p only)                 0101  0010  0  |  0 0111  |  0  0111  | PASS
  all generate                        1111  1111  0  |  1 1110  |  1  1110  | PASS
  maximum: 15+15+1                    1111  1111  1  |  1 1111  |  1  1111  | PASS
  g0 carried through p1,p2            0111  0001  0  |  0 1000  |  0  1000  | PASS
  g3 only: carry out                  1000  1000  0  |  1 0000  |  1  0000  | PASS
  alternating, all propagate          1010  0101  0  |  0 1111  |  0  1111  | PASS
  alternating + cin                   1010  0101  1  |  1 0000  |  1  0000  | PASS
  mixed g/p/kill                      0110  0011  1  |  0 1010  |  0  1010  | PASS
  critical: A=1111 B=0000 C0=0        1111  0000  0  |  0 1111  |  0  1111  | PASS
  critical: C0 0->1, S 1111->0000     1111  0000  1  |  1 0000  |  1  0000  | PASS

Phase 2: registered adder (Fig. 1(i)), one new vector per clock
  registered checks done (errors so far: 0)

Phase 3: exhaustive, 512 / 512 combinations checked, 0 failures

TOTAL: 533 checks, 0 errors -> ALL PASSED

../tb/tb_cla4.v:138: $finish called at 762000 (1ps)
````]

End of the SIMD testbench output:
#block(fill: rgb("f6f6f6"), inset: 6pt, radius: 2pt, width: 100%)[#set text(size: 6.6pt)
````
Phase 5: mode 0 exhaustive: 131072 / 131072 combinations, 0 failures (65536 with a carry crossing into CLA1)
Phase 5: mode 1 exhaustive: 131072 / 131072 combinations, 0 failures (65536 with a lower carry that had to be blocked)

TOTAL: 262170 checks, 0 errors -> ALL PASSED

../tb/tb_simd_adder8.v:171: $finish called at 262444000 (1ps)
````]

== FPGA implementation (Q2)
*Note.* The FPGA work was done together in the lab with Aditya Narayan Gaur (2025102104), using one shared Vivado project, board and oscilloscope set-up. The board photographs, scope captures and Vivado figures in this section come from that joint session. The schematics show the module names of the shared project (`cla4_reg`, `simd8_reg`). These have the same behaviour as `cla4_reg` and `simd_adder8_reg` from Q1: input and output registers around the adder, with `SIMD_MODE = 1` blocking the carry between the two nibbles.

*Board and clocking.* Both circuits were synthesised and implemented in Vivado 2026.1 for the AMD Urbana board (RealDigital, Spartan-7 xc7s50csga324-2). The top-level modules `fpga_top_cla4` and `fpga_top_simd8` wrap the registered adder in a small amount of board logic. A counter divides the 100 MHz oscillator (pin N15) down to a 1 MHz adder clock, which is slow enough to read on the LEDs and to probe on the Pmod headers. A second counter on the adder clock can drive the carry-in automatically. It toggles every 8 adder cycles (16 µs period), so the carry path can be watched on the oscilloscope without a signal generator. The pin constraints are in `urbana_cla4.xdc` and `urbana_simd8.xdc`.

#figure(table(columns: (auto, 1fr, 1fr), align: left + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Board resource*], [*4-bit CLA (`fpga_top_cla4`)*], [*SIMD adder (`fpga_top_simd8`)*],
[Slide switches], [SW3–SW0 = A, SW7–SW4 = B, SW8 = C0, SW15 = automatic C0], [SW7–SW0 = A, SW15–SW8 = B],
[Push buttons], [–], [BTN0 toggles SIMD\_MODE, BTN1 toggles C0, BTN2 = automatic C0],
[LEDs], [LD3–LD0 = S, LD4 = C4], [LD7–LD0 = S, LD8 = cout0, LD9 = cout1, LD13 = automatic C0, LD14 = C0, LD15 = SIMD\_MODE],
[Pmod A], [pin 1 clock, 2 C0, 3 C4, 4/7/8/9 = S0–S3], [pin 1 clock, 2 C0, 3 SIMD\_MODE, 4 cout0, 7 cout1],
[Pmod B], [–], [S0–S7]), caption: [Use of the board resources by the two designs.]) <tab-fpga-io>

#figure(table(columns: (1fr, auto, auto), align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Vivado report*], [*4-bit CLA*], [*SIMD adder*],
[Slice LUTs (of 32,600)], [13], [23],
[Slice registers (of 65,200)], [30], [63],
[Bonded I/O pins], [23], [49],
[Global clock buffers (BUFG)], [1], [2],
[Worst negative slack, 100 MHz constraint], [+7.862 ns], [+8.086 ns],
[Worst hold slack], [+0.249 ns], [+0.203 ns],
[Total on-chip power (dynamic part)], [0.091 W (0.019 W)], [0.109 W (0.037 W)]), caption: [Implementation results.]) <tab-fpga-impl>

Both designs meet timing with a large margin (@tab-fpga-impl). Vivado gives methodology warnings because the 1 MHz clock comes from a fabric counter rather than a clock manager. At 1 MHz the margin is so large that these warnings do not affect operation. The SIMD design uses more registers, for its buttons and mode toggles, and a second global buffer for the divided clock.

*Schematics.* The elaborated (RTL) view of the 4-bit design (@fig-fpga-rtl-cla4) shows the board logic: the clock divider (`div_reg`, `clk_add_reg`), the carry-in counter (`cnt_reg`) and the carry-in multiplexer. These sit around `u_cla`, which is expanded to show the input registers (`a_q`, `b_q`, `cin_q`), the combinational `cla4` and the output registers, matching Fig. 1(i) of the brief. After synthesis (@fig-fpga-synth) the adder becomes a few LUTs between two ranks of FDRE flip-flops. @fig-fpga-rtl-simd is the RTL view of the SIMD design: `u_simd` contains the two `cla4` blocks and the carry gate between them. Its synthesised netlist has the same form as @fig-fpga-synth, with 23 LUTs instead of 13, so it is not repeated.

#figure(image("figures/fpga_rtl_cla4.png", width: 100%), caption: [RTL schematic of `fpga_top_cla4`, with `u_cla` (`cla4_reg`) expanded: input registers, `cla4`, output registers.]) <fig-fpga-rtl-cla4>

#figure(image("figures/fpga_synth_cla4.png", width: 70%), caption: [Synthesised schematic of `cla4_reg`: FDRE flip-flops and LUTs.]) <fig-fpga-synth>

#figure(image("figures/fpga_rtl_simd8.png", width: 100%), caption: [RTL schematic of `fpga_top_simd8`, with `u_simd` (`simd8_reg`) expanded.]) <fig-fpga-rtl-simd>

*Test scenarios on the board.* Each design was programmed through the PROG/UART micro-USB port and run with the switch settings of @tab-fpga-tests. In every case the LEDs showed the expected result. The vectors cover a simple add, the all-generate case, a mixed case and the worst-case carry for the 4-bit CLA. For the SIMD adder, each pair of operands is applied in both modes, so that the same inputs show the carry crossing the nibble boundary in mode 0 and being blocked in mode 1.

#figure(table(columns: (auto, 1fr, auto), align: left + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Inputs*], [*Purpose*], [*LEDs (result)*],
[CLA: 0001 + 0001 + 0], [1 + 1], [LD1 (0\_0010), @fig-fpga-b1],
[CLA: 1111 + 1111 + 0], [15 + 15, all generate], [LD4–LD1 (1\_1110), @fig-fpga-b2],
[CLA: 1111 + 1011 + 0], [15 + 11], [LD4, LD3, LD1 (1\_1010), @fig-fpga-b3],
[CLA: 1111 + 0000 + 1], [worst-case carry], [LD4 (1\_0000)],
[SIMD mode 0: A = 2F, B = 31], [carry crosses into the upper nibble], [S = 60 (LD6, LD5), LD8],
[SIMD mode 1: A = 2F, B = 31], [carry blocked], [S = 50 (LD6, LD4), LD8, LD15],
[SIMD mode 0: A = FF, B = 01], [8-bit overflow], [S = 00, LD8, LD9],
[SIMD mode 1: A = FF, B = 01], [upper half unaffected], [S = F0 (LD7–LD4), LD8, LD15]), caption: [Board tests.]) <tab-fpga-tests>

#figure(image("figures/fpga_board_cla4_1.jpg", width: 58%), caption: [4-bit CLA, SW0 and SW4 on: 0001 + 0001 = 0\_0010, only LD1 lit.]) <fig-fpga-b1>

#figure(image("figures/fpga_board_cla4_2.jpg", width: 58%), caption: [4-bit CLA, SW0–SW7 on: 1111 + 1111 = 1\_1110 (LD4–LD1).]) <fig-fpga-b2>

#figure(image("figures/fpga_board_cla4_3.jpg", width: 58%), caption: [4-bit CLA: 1111 + 1011 = 1\_1010 (LD4, LD3, LD1).]) <fig-fpga-b3>

#figure(grid(columns: 2, gutter: 8pt,
  [#image("figures/fpga_board_simd_m0a.jpg", width: 100%) #text(8.5pt)[(a) mode 0 (LD15 off)]],
  [#image("figures/fpga_board_simd_m1a.jpg", width: 100%) #text(8.5pt)[(b) mode 1 (LD15 on)]],
  [#image("figures/fpga_board_simd_m0b.jpg", width: 100%) #text(8.5pt)[(c) mode 0, second set of inputs]],
  [#image("figures/fpga_board_simd_m1b.jpg", width: 100%) #text(8.5pt)[(d) mode 1, second set of inputs]]),
  caption: [SIMD adder on the board in both modes.]) <fig-fpga-simd-board>

*Oscilloscope waveforms.* For the scope captures the automatic carry-in was enabled, and the probes were connected to the Pmod pins through jumper wires (@fig-fpga-probe). The scope was a Keysight EDUX1052A at 2 V/div and 5 µs/div with ×10 probes, triggered on CH1 rising at 1.65 V. In every capture CH1 (yellow) is the carry-in C0: a 3.3 V square wave with a 16 µs period, high for eight adder clocks and low for eight.

- *4-bit CLA, A = 1111, B = 0000 (@fig-fpga-scope-cla).* CH2 (green) is C4 and follows C0 a few microseconds later. With C0 = 1 the sum is 1111 + 1 = 1\_0000, so the carry propagates through all four bits to C4. The visible delay is from the two register stages at 1 µs per adder clock. The adder logic itself settles in nanoseconds.
- *SIMD mode 0, A = FF, B = 00 (@fig-fpga-scope-m0).* CH2 is S4, the lowest bit of the upper nibble. It toggles opposite to C0: FF + 00 + 1 = 1\_00, so the carry out of the lower nibble enters the upper nibble and clears S4.
- *SIMD mode 1, same inputs (@fig-fpga-scope-m1).* S4 stays high while C0 keeps toggling. The carry gate holds the carry into the upper nibble at 0, so the upper half computes F + 0 = F whatever the lower half does. The two 4-bit adders are independent.

#figure(image("figures/fpga_probe_setup.jpg", width: 60%), caption: [Probe set-up: jumper wires on Pmod A of the Urbana board.]) <fig-fpga-probe>

#figure(image("figures/fpga_scope_cla4.jpg", width: 58%), caption: [4-bit CLA on the FPGA: CH1 = C0, CH2 = C4 (A = 1111, B = 0000).]) <fig-fpga-scope-cla>

#figure(image("figures/fpga_scope_simd_m0.jpg", width: 58%), caption: [SIMD mode 0: CH1 = C0; CH2 = S4 toggles because the carry propagates.]) <fig-fpga-scope-m0>

#figure(image("figures/fpga_scope_simd_m1.jpg", width: 58%), caption: [SIMD mode 1: CH1 = C0; CH2 = S4 stays constant because the carry is blocked.]) <fig-fpga-scope-m1>

The board and scope results agree with the Verilog testbenches (Q1) and the transistor-level SIMD simulations (Part II): in mode 0 the carry crosses from bit 3 into bit 4, and in mode 1 the carry gate stops it.

= Limitations and files
- Post-layout netlists contain capacitance, not wire resistance. The clock and long data wires would be somewhat slower with resistance.
- TSPC storage is dynamic: the circuit needs a running clock, and the results hold for the given model file at 1.8 V and 27 °C only. No corners were simulated.
- Worst-case delay and minimum period are over the stated vector sets, with 10 ps period resolution (20 ps for the 8-bit adders); the 8-bit sets are not exhaustive.
- Every reported number can be reproduced with the decks in `part1_cla4/sim` and `part2_simd/sim` or the scripts in `tools`.

All project files (netlists, layouts, simulation decks, Verilog sources, scripts and this report) are in the repository #link("https://github.com/swastikrc/M26_VLSI_Design_Project")[`https://github.com/swastikrc/M26_VLSI_Design_Project`]. The folders are listed below.

#figure(table(columns: 2, align: center + horizon, inset: 4.5pt, stroke: .4pt + gray, fill: (x, y) => if y == 0 { rgb("e8eefb") }, [*Folder*], [*Content*],
[part1\_cla4/netlist], [cla4\_registered\_v11.cir: final schematic netlist],
[part1\_cla4/layout], [MAGIC cells, cla4\_core, cla4\_chip; extracted netlists (\*\_post.spice)],
[part1\_cla4/sim], [NGSPICE decks for Q3 to Q11],
[part2\_simd], [carry-gate netlist, SIMD and baseline layouts, extracted netlists, decks],
[part3\_verilog], [sources, testbenches, logs, VCD files],
[tools], [layout generator, extraction and LVS, simulation and report scripts, result files]), caption: [Project folder.])

= References
[1] N. H. E. Weste and D. M. Harris, _CMOS VLSI Design: A Circuits and Systems Perspective_, 4th ed. Boston, MA, USA: Addison-Wesley, 2011. \
[2] M. M. Mano, _Digital Logic and Computer Design_. Englewood Cliffs, NJ, USA: Prentice-Hall, 1979. \
[3] J. P. Hayes, _Computer Architecture and Organization_, 3rd ed. New York, NY, USA: McGraw-Hill, 1998. \
[4] S. Brown and Z. Vranesic, _Fundamentals of Digital Logic with Verilog Design_, 3rd ed. New York, NY, USA: McGraw-Hill, 2014. \
[5] J. L. Hennessy and D. A. Patterson, _Computer Architecture: A Quantitative Approach_, 6th ed. Cambridge, MA, USA: Morgan Kaufmann, 2017. \
[6] J. M. Rabaey, A. Chandrakasan, and B. Nikolić, _Digital Integrated Circuits: A Design Perspective_, 2nd ed. Upper Saddle River, NJ, USA: Prentice Hall, 2003. \
[7] A. Weinberger and J. L. Smith, "A logic for high-speed addition," _National Bureau of Standards Circular 591_, pp. 3–12, 1958. \
[8] I. Koren, _Computer Arithmetic Algorithms_, 2nd ed. Natick, MA, USA: A K Peters, 2002. \
[9] O. J. Bedrij, "Carry-select adder," _IRE Transactions on Electronic Computers_, vol. EC-11, no. 3, pp. 340–346, Jun. 1962. \
[10] J. Yuan and C. Svensson, "High-speed CMOS circuit technique," _IEEE Journal of Solid-State Circuits_, vol. 24, no. 1, pp. 62–70, Feb. 1989. \
[11] P. M. Kogge and H. S. Stone, "A parallel algorithm for the efficient solution of a general class of recurrence equations," _IEEE Transactions on Computers_, vol. C-22, no. 8, pp. 786–793, Aug. 1973. \
[12] R. P. Brent and H. T. Kung, "A regular layout for parallel adders," _IEEE Transactions on Computers_, vol. C-31, no. 3, pp. 260–264, Mar. 1982. \
[13] I. Sutherland, B. Sproull, and D. Harris, _Logical Effort: Designing Fast CMOS Circuits_. San Francisco, CA, USA: Morgan Kaufmann, 1999. \
[14] J. K. Ousterhout, G. T. Hamachi, R. N. Mayo, W. S. Scott, and G. S. Taylor, "Magic: A VLSI layout system," in _Proc. 21st Design Automation Conference_, 1984, pp. 152–159. \
[15] H. Vogt, G. Atkinson, and P. Nenzi, _Ngspice User's Manual_ (ngspice-46). [Online]. Available: https://ngspice.sourceforge.io \
[16] MOSIS, _MOSIS Scalable CMOS (SCMOS) Design Rules_, revision 8.00. Marina del Rey, CA, USA: USC Information Sciences Institute. \
[17] Y. Cheng, M. Chan, K. Hui, M.-C. Jeng, Z. Liu, J. Huang, K. Chen, J. Chen, R. Tu, P. K. Ko, and C. Hu, _BSIM3v3 Manual_. Berkeley, CA, USA: University of California, Berkeley, 1996. \
[18] R. B. Lee, "Subword parallelism with MAX-2," _IEEE Micro_, vol. 16, no. 4, pp. 51–59, Aug. 1996. \
[19] A. Peleg and U. Weiser, "MMX technology extension to the Intel architecture," _IEEE Micro_, vol. 16, no. 4, pp. 42–50, Aug. 1996. \
[20] S. Williams, _Icarus Verilog_. [Online]. Available: https://steveicarus.github.io/iverilog/ \
[21] T. Bybell, _GTKWave Electronic Waveform Viewer_. [Online]. Available: https://gtkwave.sourceforge.net \

