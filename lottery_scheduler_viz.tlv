// ============================================================
// lottery_scheduler_viz.tlv — Days 4-5
// Makerchip \viz_js visualization: colored client boxes with
// live winner highlighting, plus a running bar chart of each
// client's win count.
//
// This file is a reference snippet, not standalone-runnable.
// See lottery_scheduler_top.tlv for the full integrated module
// you can paste into Makerchip.
//
// Notes on getting \viz_js right in Makerchip:
// - JS string literals inside \viz_js should use double quotes.
//   Single-quoted strings can conflict with TL-Verilog's own use
//   of single quotes as a structural delimiter, causing M4/M5
//   preprocessor "quote never closed" errors.
// - Live signal references (e.g. reading $winner's value) must
//   stay in single quotes, e.g. '$winner'.asInt() — this is the
//   one place double quotes will silently break, since it gets
//   read as a literal string instead of pulling the signal value.
// ============================================================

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
