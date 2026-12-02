# VLSI Design course project - Swastik Roy Chowdhury, 2025102091

| Folder | Content |
|---|---|
| `part1_cla4/netlist` | `cla4_registered_v11.cir` - final schematic netlist (run it from `tech/`, or copy `TSMC_180nm.txt` next to it) |
| `part1_cla4/layout` | Magic cells, `cla4_core`, `cla4_chip` (+ `_flat` copies used for extraction), `*_post.spice` extracted netlists |
| `part1_cla4/sim` | NGSPICE decks: `q3_*` blocks, `q4_*` flip-flop clk-to-Q, `q6_*` schematic, `q9/q10/q11_*` post-layout |
| `part2_simd` | carry-gate netlist, `simd8_chip` / `base8_chip` layouts, extracted netlists, `q4a_*` decks |
| `part3_verilog` | sources, testbenches, logs, VCDs. FPGA part not included |
| `report` | report PDF, its source and figures |
| `tools` | layout generator, extraction/LVS, simulation and report scripts, result files (`results/`) |
| `tech`, `reference` | technology files, project brief, the two mid-evaluation cells |

Open a layout:   cd part1_cla4/layout && magic -T ../../tech/SCN6M_DEEP.09.tech27 cla4_chip.mag      (then `select top cell`, `expand`, `drc why`)
Run a deck:      cd part1_cla4/sim && ngspice q9_critical_postlayout.cir
Verilog:         cd part3_verilog/sim && iverilog -o t ../src/cla4.v ../tb/tb_cla4.v && vvp t

Note: `ext2spice` of the Fedora build magic-8.3.590 drops all transistors with this technology file.
The netlists here were converted from Magic's own `.ext` files by `tools/extspice.py` and checked by LVS.
