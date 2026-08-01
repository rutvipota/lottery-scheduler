// ============================================================
// arbiter.tlv — Day 2
// 4-client ticket arbiter: reduces the LFSR's random value into
// a ticket range, walks cumulative ticket boundaries, and
// outputs a one-hot winner signal.
//
// This file is a reference snippet, not standalone-runnable.
// See lottery_scheduler_top.tlv for the full integrated module
// you can paste into Makerchip.
// ============================================================

// ---- ARBITER PARAMETERS ----
m4_define(['M4_NUM_CLIENTS'], 4)
m4_define(['M4_TOTAL_TICKETS'], 8)
// ticket counts per client: C0=1, C1=2, C2=1, C3=4

// ---- ARBITER LOGIC ----
// Goes inside |lfsr @1, after $rand_val is computed (see lfsr.tlv)

$ticket_pick[3:0] = $rand_val % M4_TOTAL_TICKETS;

// cumulative ticket boundaries
$c0_hi[3:0] = 4'd1;   // client 0 owns [0,1)
$c1_hi[3:0] = 4'd3;   // client 1 owns [1,3)
$c2_hi[3:0] = 4'd4;   // client 2 owns [3,4)
// client 3 owns [4,8) implicitly

// one-hot winner signal
$winner[3:0] =
   ($ticket_pick < $c0_hi) ? 4'b0001 :
   ($ticket_pick < $c1_hi) ? 4'b0010 :
   ($ticket_pick < $c2_hi) ? 4'b0100 :
                             4'b1000;
