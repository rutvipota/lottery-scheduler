# TL-Verilog Lottery Scheduler

A lottery-ticket scheduler built in TL-Verilog on Makerchip, done as part of the Redwood EDA Summer Mentorship Program under Steve Hoover. Four clients hold weighted "tickets," an LFSR picks a random number each cycle, and an arbiter maps that number onto the ticket ranges to pick a winner. Win counts are tracked per client and rendered live with a `\viz_js` bar chart.

Built over 5 days: LFSR → arbiter → win counters + parameterization → visualization.

## Files

| File | What it is |
|---|---|
| `lottery_scheduler_top.tlv` | Final integrated module — LFSR + arbiter + counters + viz, all in one. **This is the one to paste into Makerchip.** |
| `lfsr.tlv` | Day 1: the 8-bit Fibonacci LFSR, broken out and commented on its own |
| `arbiter.tlv` | Day 2: the 4-client ticket arbiter, broken out and commented on its own |
| `win_counters.tlv` | Day 3: win counters + M4 parameterization, broken out and commented on its own |
| `lottery_scheduler_viz.tlv` | Days 4-5: the `\viz_js` Fabric.js visualization block, broken out and commented on its own |

## How it works

**LFSR (Day 1)** — 8-bit Fibonacci LFSR, width parameterized with M4, seeded at `8'hA5` so it can't get stuck at all-zero. Feedback taps bits 7, 5, 4, 3.

Hit a combinational loop early on from referencing `$lfsr_reg` on the right-hand side of its own assignment — Verilator read that as a same-cycle reference and threw an "active region did not converge" error. Fixed by writing it as `>>1$lfsr_reg` so it explicitly pulls the previous cycle's value, like a real flip-flop.

**Arbiter (Day 2)** — Four clients with ticket counts of 1, 2, 1, 4 (8 total). Each cycle the LFSR output gets mapped into `[0, total_tickets)` with `% total_tickets`, then the arbiter walks the cumulative ticket ranges to find the winner and outputs a one-hot signal. Spot-checked by hand against the ranges across multiple cycles — winners matched every time.

**Win counters + parameterization (Day 3)** — Added a per-client counter that increments on that client's winner bit. Replaced hardcoded ticket values with M4 parameters (`M4_TICKETS_0` through `M4_TICKETS_3`) so changing ticket counts auto-updates the boundaries. Counts looked uneven at first just from small sample size — converged to the expected distribution over longer runs.

**Visualization (Days 4-5)** — Used Makerchip's `\viz_js` block with Fabric.js to draw four client boxes and a live win-count bar chart, updated in `render()`. This took the most time: `\viz_js` syntax has quirks that don't show up elsewhere in TL-Verilog, and getting the display to stay synced with the simulation (instead of lagging or holding stale values) took some tracing through how Makerchip handles signal references inside the block.

## Results

Ran for 300 cycles. Ticket split is 1/2/1/4 out of 8 → expected win distribution 12.5% / 25% / 12.5% / 50%.

| Cycle 0 | Cycle 49 | Cycle 300 |
|---|---|---|
| ![cycle 0](docs/images/viz_cycle0.png) | ![cycle 49](docs/images/viz_cycle49.png) | ![cycle 300](docs/images/viz_cycle300.png) |

Counters start at 0 with the winner highlight working from cycle 0. By cycle 49 the bars are already separating, with client 3 (yellow, 4 tickets) pulling ahead. By cycle 300 the distribution has clearly converged to the ticket-weighted probabilities — client 3 far ahead, clients 1/2 tracking close together, client 0 trailing.

### Waveforms

<details>
<summary>LFSR — seeds at 0xA5, new value every cycle, never repeats</summary>

![LFSR waveform](docs/images/waveform_lfsr.png)
</details>

<details>
<summary>Arbiter — ticket_pick mapped to one-hot winner</summary>

![Arbiter waveform](docs/images/waveform_arbiter.png)
</details>

<details>
<summary>Win counters — incrementing in step with the winner signal</summary>

![Win counters waveform](docs/images/waveform_win_counters.png)
</details>

## Running it

Paste `lottery_scheduler_top.tlv` into [Makerchip](https://makerchip.com/) and run. It's set to pass after 300 cycles (`*passed = *cyc_cnt > 300`).
