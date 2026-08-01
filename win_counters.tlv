// ============================================================
// win_counters.tlv — Day 3
// Per-client win counters + M4 parameterization of ticket
// counts (replaces the hardcoded values in arbiter.tlv).
//
// This file is a reference snippet, not standalone-runnable.
// See lottery_scheduler_top.tlv for the full integrated module
// you can paste into Makerchip.
// ============================================================

// ---- PARAMETERIZED TICKET COUNTS ----
m4_define(['M4_NUM_CLIENTS'], 4)
m4_define(['M4_TICKETS_0'], 1)
m4_define(['M4_TICKETS_1'], 2)
m4_define(['M4_TICKETS_2'], 1)
m4_define(['M4_TICKETS_3'], 4)
m4_define(['M4_TOTAL_TICKETS'],
   m4_eval(M4_TICKETS_0 + M4_TICKETS_1 + M4_TICKETS_2 + M4_TICKETS_3))

// Ticket boundaries now derive from the params above instead of
// being hardcoded — change a M4_TICKETS_N value and every
// downstream boundary and total updates automatically.
$c0_hi[3:0] = M4_TICKETS_0;
$c1_hi[3:0] = m4_eval(M4_TICKETS_0 + M4_TICKETS_1);
$c2_hi[3:0] = m4_eval(M4_TICKETS_0 + M4_TICKETS_1 + M4_TICKETS_2);
// client 3 owns the remainder up to M4_TOTAL_TICKETS implicitly

// ---- WIN COUNTERS ----
// One 16-bit counter per client, incremented whenever that
// client's winner bit fires. Held at 0 during reset.
$win_count0[15:0] = $reset ? 16'd0 : >>1$win_count0 + ($winner[0] ? 16'd1 : 16'd0);
$win_count1[15:0] = $reset ? 16'd0 : >>1$win_count1 + ($winner[1] ? 16'd1 : 16'd0);
$win_count2[15:0] = $reset ? 16'd0 : >>1$win_count2 + ($winner[2] ? 16'd1 : 16'd0);
$win_count3[15:0] = $reset ? 16'd0 : >>1$win_count3 + ($winner[3] ? 16'd1 : 16'd0);
