// Notify crossings (N1-N6). m's step() gives its edge number k to a at
// edges 2-4 and k | 8'h80 to b at edge 4; c, with no subscriber, at edge 3
// (dropped, N5). The give at edge 2 is in reset: dropped (N6). Subscribers
// s1 (tag 8'h10) and s2 (8'h20) are on a, s3 (8'h40) on b; each counts the
// item into w.cnt and records tag | item to r with try_put. Edge 3
// delivers 13, 23; edge 4 delivers 14, 24 (a, in subscription order) then
// c4 (b, created after a) (N2, N3): r shows them from row 5, one per row.
// w's run() starts at edge 3 and ticks to edge 4: the items of edge 4 are
// delivered before it resumes, so it records cnt 5, shown from row 6.
`timescale 1ns/1ps
`include "fw_hdl_macros.svh"

package scenario;
    import fw_hdl_pkg::*;
    `include "test_proc.svh"
    `include "test_rec.svh"

    class mon extends fw_component implements fw_step_if;
        `fw_component_utils(mon)
        fw_sync_notify #(bit [7:0]) a, b, c;
        bit [7:0] k;
        virtual function void build();
            a = fw_sync_notify #(bit [7:0])::create("a", this);
            b = fw_sync_notify #(bit [7:0])::create("b", this);
            c = fw_sync_notify #(bit [7:0])::create("c", this);
        endfunction
        virtual function void step();
            k++;
            if (k >= 2 && k <= 4) a.give(k);
            if (k == 4) b.give(k | 8'h80);
            if (k == 3) c.give(k);
        endfunction
    endclass

    // Runs from edge 3; at edge 4 records what the subscribers counted.
    class wtr extends fw_component implements fw_run_if;
        `fw_component_utils(wtr)
        int               cnt;
        test_rec #(bit [7:0]) q;
        virtual function void build();
            q = test_rec #(bit [7:0])::create("q", this);
        endfunction
        virtual task run();
            fw_clock_domain::tick(this, 1);     // edge 4
            q.put(cnt);
        endtask
    endclass

    class sub implements fw_notify_if #(bit [7:0]);
        bit [7:0]             tag;
        test_rec #(bit [7:0]) r;
        wtr                   w;
        function new(bit [7:0] tag, test_rec #(bit [7:0]) r, wtr w);
            this.tag = tag;
            this.r = r;
            this.w = w;
        endfunction
        virtual function void notify(input bit [7:0] t);
            w.cnt++;
            void'(r.in.try_put(tag | t));
        endfunction
    endclass

    class top extends test_proc_top;
        `fw_component_utils(top)
        mon                   m;
        wtr                   w;
        test_rec #(bit [7:0]) r;
        sub                   s1, s2, s3;
        virtual function void build();
            super.build();
            m = mon::create("m", this);
            w = wtr::create("w", this);
            r = test_rec #(bit [7:0])::create("r", this);
        endfunction
        virtual function void connect();
            super.connect();
            s1 = new(8'h10, r, w);
            s2 = new(8'h20, r, w);
            s3 = new(8'h40, r, w);
            m.a.subscribe(s1);
            m.a.subscribe(s2);
            m.b.subscribe(s3);
        endfunction
    endclass

endpackage
