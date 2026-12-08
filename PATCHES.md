# Our changes to Arlet/verilog-6502

Branch `ours` = upstream `master` (e930327) plus the commits below. Upstream is
https://github.com/Arlet/verilog-6502 (open source, unmaintained since 2023; issue #4 is the reset write bug).
Nothing has been sent upstream. Each fix is also on its own branch `fix/<name>` of this fork, one commit,
ready to propose.

Kind: "fix at cause" = a bug in the core fixed where it is, upstreamable. "needs test" = the commit has no
test inside this repository; the testbench that proves it lives in the Kairos project (kairos-cpus,
sim/tb_fixes.v and the lockstep against the Kairos 6502 contract), so a test in upstream's form is still to be written.

| Commit | Branch | Bug | Reason | Kind | Upstream status |
|---|---|---|---|---|---|
| 9d54787 | fix/reset-write-enable (cd31188) | Reset runs the BRK sequence and writes PCH, PCL and P to the stack page, even while reset is held | NMOS 6502 does the three stack cycles of reset as reads (visual6502 traces, 64doc) | fix at cause, needs test | not sent; upstream issue #4 describes it |
| 422ec5d | fix/brk-b-flag (614d5e2) | Pushed B flag comes from the live IRQ line in BRK2: BRK with IRQ high pushes B=0, IRQ dropping during entry pushes B=1 | B must be decided at entry (BRK=1, IRQ/NMI=0) | fix at cause, needs test | not sent |
| f2de4b6 | fix/brk-adc-decode (15be80a) | adc_sbc / adc_bcd re-decoded in BRK0 from a data byte that is not an opcode: BRK changes C or V, and with D=1 the stack pointer is BCD-adjusted | BRK affects only I and S (MCS6500 manual) | fix at cause, needs test | not sent |
| 205653f | fix/decimal-after-cld-sed (669fbcd) | ADC decoded right after CLD, SED or PLP runs in the old decimal mode | D sets the mode of every following ADC/SBC | fix at cause, needs test | not sent |
| 77bc66f | none | Lost NMI and lost BRK around vector choice | First attempt; it removed the NMOS NMI takeover of BRK. Superseded by 0b318b9, kept because `ours` history is published | superseded | not sent, do not send |
| 0b318b9 | fix/nmi-lost-during-brk (151e7f1) | An NMI edge captured at the end of BRK2 is cleared in BRK3 after the vector was chosen, so that NMI is lost | One-line fix: clear NMI_edge in BRK2 with the vector choice; the NMOS takeover of BRK by an NMI edge in BRK0/BRK1 stays (project decision) | fix at cause, needs test | not sent |
| b18eb0b | none | Three separate conformance bugs in one commit: (1) RMW does not write the old value back before the new one, (2) decimal ADC V flag taken after the decimal high adjust, (3) JMP (ind) carries into the pointer high byte at a page end | NMOS 6502 behaviour | fix at cause, needs test; must be split into three commits before upstreaming | not sent |

Known problems with the history (published, so not rewritten): b18eb0b carries a `Co-Authored-By` AI trailer
and bundles three fixes; 77bc66f is reverted in effect by 0b318b9. The per-fix branches are the clean form.
