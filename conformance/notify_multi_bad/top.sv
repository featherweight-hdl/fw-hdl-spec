// FW-E-NOTIFY-MULTI (N8), on the crossing: m's step() gives twice to a at
// edge 3. The second item is dropped: the subscriber records only the
// first, 8'h11, shown from row 5.
`timescale 1ns/1ps
`include "fw_hdl_macros.svh"

package scenario;
    import fw_hdl_pkg::*;
    `include "test_proc.svh"
    `include "test_rec.svh"

    class mon extends fw_component implements fw_step_if;
        `fw_component_utils(mon)
        fw_sync_notify #(bit [7:0]) a;
        bit [7:0] k;
        virtual function void build();
            a = fw_sync_notify #(bit [7:0])::create("a", this);
        endfunction
        virtual function void step();
            k++;
            if (k == 3) begin
                a.give(8'h11);
                a.give(8'h22);
            end
        endfunction
    endclass

    class sub implements fw_notify_if #(bit [7:0]);
        test_rec #(bit [7:0]) r;
        virtual function void notify(input bit [7:0] t);
            void'(r.in.try_put(t));
        endfunction
    endclass

    class top extends test_proc_top;
        `fw_component_utils(top)
        mon                   m;
        test_rec #(bit [7:0]) r;
        sub                   s;
        virtual function void build();
            super.build();
            m = mon::create("m", this);
            r = test_rec #(bit [7:0])::create("r", this);
        endfunction
        virtual function void connect();
            super.connect();
            s = new;
            s.r = r;
            m.a.subscribe(s);
        endfunction
    endclass

endpackage
