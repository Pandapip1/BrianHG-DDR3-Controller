# Our changes to BrianHG-DDR3-Controller

Branch `ours` = upstream a2b1746 (v1.60-10) plus the commits below. Upstream is
https://github.com/BrianHGinc/BrianHG-DDR3-Controller (open source, Unlicense since 2026-11-23; the author answers
issues, issue #3 was the licence question). Nothing has been sent upstream.

Kind: "performance" = a clock-speed change for Cyclone IV, not a bug workaround, cycle-exact against the commit
before it unless noted. "fix at cause" = bug fixed where it is, upstreamable. Branch names are the prepared
upstream branches on our fork.

| Commit | Bug or need | Reason | Kind | Upstream status |
|---|---|---|---|---|
| 8cd52e5 | CMD_SEQUENCER stage-4 busy decision is the failing CK/2 path at 400 MHz (slow 85 C) | register S4_busy, predicted one clock early; lockstep 10M cycles x 4 parameter sets, 0 mismatches | performance | not sent (perf/cmd-sequencer-fmax) |
| 29951d3 | S2_load / S1_load / IN_BUSY depend on OUT_ACK and the busy flag | skid entry between stages 2 and 3; command order unchanged, refresh insertion can move relative to commands | performance, not cycle-exact | not sent (perf/cmd-sequencer-fmax) |
| eacae10 | Read-burst position compare adds a LUT level before the nine read-store strobes (450 MHz read-latch domain) | register RDQ_POS == 3 | performance | not sent (perf/read-burst-position-register) |
| a11f82d | Command pins use a DDIO pair with equal halves; write data / mask held in S3 and S4 data registers | one output register per command bit (FAST_OUTPUT_REGISTER), 4-entry write-data FIFO, one-hot S3 bank; lockstep 5 seeds x 2M cycles x 4 configurations, 0 mismatches | performance | not sent (perf/cmd-output-register) |
| 7aba647 | The refresh generator is held in reset until DDR3_READY, so no REF is issued during the read calibration (69 to 78 REF owed, at most 8 may be postponed; JESD79-3F) | init sequencer counts tREFI from ZQCL, issues the owed REFs between MPR-mode reads and before DDR3_READY; test bench BrianHG_DDR3_REFRESH_CHECK.sv added (fails before, passes after) | fix at cause, with test | not sent (fix/refresh-during-read-calibration) |

Files in this repository use CRLF line endings; keep them when editing.
