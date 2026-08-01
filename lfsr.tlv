// ============================================================
// lfsr.tlv — Day 1
// 8-bit Fibonacci LFSR, parameterized width, nonzero seed.
//
// This file is a reference snippet, not standalone-runnable.
// See lottery_scheduler_top.tlv for the full integrated module
// you can paste into Makerchip.
// ============================================================

// ---- LFSR PARAMETERS ----
m4_define(['M4_LFSR_WIDTH'], 8)
m4_define(['M4_LFSR_SEED'], 8'hA5)

// ---- LFSR LOGIC ----
// Goes inside |lfsr @1 (or your pipeline of choice)

// $reset = *reset;   // pull reset into the pipeline

// Note the >>1 on every self-reference to $lfsr_reg below.
// Without it, $lfsr_reg refers to itself same-cycle, which
// Verilator reads as a combinational loop ("active region did
// not converge"). >>1$lfsr_reg correctly grabs the *previous*
// cycle's value, like a real flip-flop.

$feedback = >>1$lfsr_reg[7] ^ >>1$lfsr_reg[5] ^ >>1$lfsr_reg[4] ^ >>1$lfsr_reg[3];

$lfsr_reg[M4_LFSR_WIDTH-1:0] =
   $reset ? M4_LFSR_SEED :
            {>>1$lfsr_reg[M4_LFSR_WIDTH-2:0], $feedback};

$rand_val[M4_LFSR_WIDTH-1:0] = $lfsr_reg;
