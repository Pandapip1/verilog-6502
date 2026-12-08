# Our changes to Arlet/verilog-6502

Branch `ours` = upstream `master` (e930327) plus the commits below. Upstream is
https://github.com/Arlet/verilog-6502 (open source, unmaintained since 2023; issue #4 is the reset write bug).
Nothing has been sent upstream. Tests: branch `test/harness` (a1ca905, off e930327) adds `test/` (Icarus
Verilog harness, `test/run.sh`) and a CI workflow. Each fix is on its own branch `fix/<name>-t`, one commit on
top of `test/harness` that adds the fix and its test case; each test fails without the fix and passes with it.

Kind: "fix at cause" = a bug in the core fixed where it is, upstreamable. "tested" = its test is in `test/`.

| Commit | Branch | Bug | Reason | Kind | Upstream status |
|---|---|---|---|---|---|
| 9d54787 | fix/reset-write-enable-t (144b2e9, test/reset_write_test.v) | Reset runs the BRK sequence and writes PCH, PCL and P to the stack page, even while reset is held | NMOS 6502 does the three stack cycles of reset as reads (visual6502 traces, 64doc) | fix at cause, tested | not sent; upstream issue #4 describes it |
| 422ec5d | fix/brk-b-flag-t (8d36978, test/brk_b_flag_test.v) | Pushed B flag comes from the live IRQ line in BRK2: BRK with IRQ high pushes B=0, IRQ dropping during entry pushes B=1 | B must be decided at entry (BRK=1, IRQ/NMI=0) | fix at cause, tested | not sent |
| f2de4b6 | fix/brk-adc-decode-t (c2b197e, test/brk_flags_test.v) | adc_sbc / adc_bcd re-decoded in BRK0 from a data byte that is not an opcode: BRK changes C or V, and with D=1 the stack pointer is BCD-adjusted | BRK affects only I and S (MCS6500 manual) | fix at cause, tested | not sent |
| 205653f | fix/decimal-after-cld-sed-t (e9c0007, test/decimal_mode_switch_test.v) | ADC decoded right after CLD, SED or PLP runs in the old decimal mode | D sets the mode of every following ADC/SBC | fix at cause, tested | not sent |
| 77bc66f | none | Lost NMI and lost BRK around vector choice | First attempt; it removed the NMOS NMI takeover of BRK. Superseded by 0b318b9, kept because `ours` history is published | superseded | never send; on no send list |
| 0b318b9 | fix/nmi-lost-during-brk-t (f99587f, test/nmi_during_brk_test.v) | An NMI edge captured at the end of BRK2 is cleared in BRK3 after the vector was chosen, so that NMI is lost | One-line fix: clear NMI_edge in BRK2 with the vector choice; the NMOS takeover of BRK by an NMI edge in BRK0/BRK1 stays (project decision) | fix at cause, tested | not sent |
| b18eb0b | split, see below | Three separate conformance bugs in one commit | NMOS 6502 behaviour | split into the three rows below; branch `ours-split` (7cf2b0c) = 0b318b9 + the three commits, tree identical to b18eb0b | send the three `fix/*-t` branches, never b18eb0b |
| a0542e7 (ours-split) | fix/rmw-dummy-write-t (2ace3b1, test/rmw_write_test.v) | RMW does not write the old value back before the new one | NMOS 6502 writes the unmodified value in the cycle after the read | fix at cause, tested | not sent |
| 3ee8d59 (ours-split) | fix/decimal-adc-overflow-t (db67237, test/decimal_overflow_test.v) | Decimal ADC V taken from CO, which includes the decimal high adjust carry | NMOS ADC V comes from the binary carry | fix at cause, tested | not sent |
| 7cf2b0c (ours-split) | fix/jmp-indirect-page-wrap-t (9e75e12, test/jmp_indirect_test.v) | JMP ($xxFF) carries into the pointer high byte | NMOS increments only the pointer low byte | fix at cause, tested | not sent |

Known problems with the history: b18eb0b carries a `Co-Authored-By` AI trailer and bundles three fixes; 77bc66f is
reverted in effect by 0b318b9. Resolution: `ours` stays as published and its history is not rewritten. Every fix is being
rebuilt as new bot-signed commits without the AI trailer, on branches `fix/*-t` (each with its test, on a test/harness base).
The Kairos pin will move to a new branch built from those, and only those commits are sent upstream, never anything on `ours`.
`ours-split` (same tree as `ours`, b18eb0b split in three) is superseded by that rebuild.
