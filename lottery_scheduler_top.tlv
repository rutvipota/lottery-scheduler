\m4_TLV_version 1d: tl-x.org
// ============================================================
// lottery_scheduler_top.tlv
// Final integrated lottery scheduler: LFSR + arbiter + win
// counters + visualization, all in one module.
//
// This is the file to paste directly into Makerchip's IDE.
// See lfsr.tlv, arbiter.tlv, win_counters.tlv, and
// lottery_scheduler_viz.tlv for the individual pieces broken
// out and commented separately.
// ============================================================

\m4_TLV_version 1d: tl-x.org
\SV
   m4_makerchip_module

\TLV
   // ============ LFSR PARAMETERS (Day 1) ============
   m4_define(['M4_LFSR_WIDTH'], 8)
   m4_define(['M4_LFSR_SEED'], 8'hA5)

   // ============ ARBITER PARAMETERS (Days 2-3) ============
   m4_define(['M4_NUM_CLIENTS'], 4)
   m4_define(['M4_TICKETS_0'], 1)
   m4_define(['M4_TICKETS_1'], 2)
   m4_define(['M4_TICKETS_2'], 1)
   m4_define(['M4_TICKETS_3'], 4)
   m4_define(['M4_TOTAL_TICKETS'],
      m4_eval(M4_TICKETS_0 + M4_TICKETS_1 + M4_TICKETS_2 + M4_TICKETS_3))

   // ============ LFSR + ARBITER + COUNTERS + VIZ ============
   |lfsr
      @1
         $reset = *reset;

         // --- LFSR (Day 1) ---
         // >>1$lfsr_reg references the *previous* cycle's value.
         // Without the >>1, this becomes a same-cycle self
         // reference, which creates a combinational loop and
         // fails to converge in simulation.
         $feedback = >>1$lfsr_reg[7] ^ >>1$lfsr_reg[5] ^ >>1$lfsr_reg[4] ^ >>1$lfsr_reg[3];

         $lfsr_reg[M4_LFSR_WIDTH-1:0] =
            $reset ? M4_LFSR_SEED :
                     {>>1$lfsr_reg[M4_LFSR_WIDTH-2:0], $feedback};

         $rand_val[M4_LFSR_WIDTH-1:0] = $lfsr_reg;

         // --- ARBITER (Day 2, parameterized Day 3) ---
         $ticket_pick[3:0] = $rand_val % M4_TOTAL_TICKETS;

         $c0_hi[3:0] = M4_TICKETS_0;
         $c1_hi[3:0] = m4_eval(M4_TICKETS_0 + M4_TICKETS_1);
         $c2_hi[3:0] = m4_eval(M4_TICKETS_0 + M4_TICKETS_1 + M4_TICKETS_2);
         // client 3 owns the remainder up to M4_TOTAL_TICKETS implicitly

         $winner[3:0] =
            ($ticket_pick < $c0_hi) ? 4'b0001 :
            ($ticket_pick < $c1_hi) ? 4'b0010 :
            ($ticket_pick < $c2_hi) ? 4'b0100 :
                                      4'b1000;

         // --- WIN COUNTERS (Day 3) ---
         $win_count0[15:0] = $reset ? 16'd0 : >>1$win_count0 + ($winner[0] ? 16'd1 : 16'd0);
         $win_count1[15:0] = $reset ? 16'd0 : >>1$win_count1 + ($winner[1] ? 16'd1 : 16'd0);
         $win_count2[15:0] = $reset ? 16'd0 : >>1$win_count2 + ($winner[2] ? 16'd1 : 16'd0);
         $win_count3[15:0] = $reset ? 16'd0 : >>1$win_count3 + ($winner[3] ? 16'd1 : 16'd0);

         // --- VISUALIZATION (Days 4-5) ---
         \viz_js
            box: {left: 0, top: 0, width: 320, height: 220, strokeWidth: 0},
            init() {
               return {
                  box0: new fabric.Rect({left: 20, top: 20, width: 50, height: 50, fill: "#e74c3c", stroke: "black", strokeWidth: 2}),
                  box1: new fabric.Rect({left: 90, top: 20, width: 50, height: 50, fill: "#3498db", stroke: "black", strokeWidth: 2}),
                  box2: new fabric.Rect({left: 160, top: 20, width: 50, height: 50, fill: "#2ecc71", stroke: "black", strokeWidth: 2}),
                  box3: new fabric.Rect({left: 230, top: 20, width: 50, height: 50, fill: "#f1c40f", stroke: "black", strokeWidth: 2}),
                  bar0: new fabric.Rect({left: 25, top: 200, width: 40, height: 0, fill: "#e74c3c"}),
                  bar1: new fabric.Rect({left: 95, top: 200, width: 40, height: 0, fill: "#3498db"}),
                  bar2: new fabric.Rect({left: 165, top: 200, width: 40, height: 0, fill: "#2ecc71"}),
                  bar3: new fabric.Rect({left: 235, top: 200, width: 40, height: 0, fill: "#f1c40f"}),
                  label0: new fabric.Text("0", {left: 45, top: 190, originX: "center", fontSize: 12}),
                  label1: new fabric.Text("0", {left: 115, top: 190, originX: "center", fontSize: 12}),
                  label2: new fabric.Text("0", {left: 185, top: 190, originX: "center", fontSize: 12}),
                  label3: new fabric.Text("0", {left: 255, top: 190, originX: "center", fontSize: 12})
               }
            },
            render() {
               let winner = '$winner'.asInt()
               let obj = this.obj
               obj.box0.set({strokeWidth: (winner & 1) ? 6 : 2, stroke: (winner & 1) ? "black" : "gray"})
               obj.box1.set({strokeWidth: (winner & 2) ? 6 : 2, stroke: (winner & 2) ? "black" : "gray"})
               obj.box2.set({strokeWidth: (winner & 4) ? 6 : 2, stroke: (winner & 4) ? "black" : "gray"})
               obj.box3.set({strokeWidth: (winner & 8) ? 6 : 2, stroke: (winner & 8) ? "black" : "gray"})

               let c0 = '$win_count0'.asInt()
               let c1 = '$win_count1'.asInt()
               let c2 = '$win_count2'.asInt()
               let c3 = '$win_count3'.asInt()
               let scale = 3

               obj.bar0.set({height: c0 * scale, top: 200 - c0 * scale})
               obj.bar1.set({height: c1 * scale, top: 200 - c1 * scale})
               obj.bar2.set({height: c2 * scale, top: 200 - c2 * scale})
               obj.bar3.set({height: c3 * scale, top: 200 - c3 * scale})

               obj.label0.set({text: c0.toString(), top: 190 - c0 * scale})
               obj.label1.set({text: c1.toString(), top: 190 - c1 * scale})
               obj.label2.set({text: c2.toString(), top: 190 - c2 * scale})
               obj.label3.set({text: c3.toString(), top: 190 - c3 * scale})
            }

   *passed = *cyc_cnt > 300;
   *failed = 1'b0;

\SV
   endmodule
