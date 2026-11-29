// FW-E-TASK-SIGNAL (N4), on the component whose signal is named: a
// subscriber's notify reads m's output seen. m gives at edge 3.
`timescale 1ns/1ps
`include "fw_hdl_macros.svh"

package scenario;
    import fw_hdl_pkg::*;
    `include "test_proc.svh"

    typedef class mon;

    class sub implements fw_notify_if #(bit [7:0]);
        mon m;
        bit v;
        virtual function void notify(input bit [7:0] t);
            v = m.seen.read();
        endfunction
    endclass

    class mon extends fw_component implements fw_step_if;
        `fw_component_utils(mon)
        fw_sync_notify #(bit [7:0]) a;
        fw_output #(bit)            seen;
        bit [7:0] k;
        virtual function void build();
            a    = fw_sync_notify #(bit [7:0])::create("a", this);
            seen = fw_output #(bit)::create("seen", this);
        endfunction
        virtual function void step();
            k++;
            seen.write(k >= 3);
            if (k == 3) a.give(k);
        endfunction
    endclass

    class top extends test_proc_top;
        `fw_component_utils(top)
        mon m;
        sub s;
        virtual function void build();
            super.build();
            m = mon::create("m", this);
        endfunction
        virtual function void connect();
            super.connect();
            s = new;
            s.m = m;
            m.a.subscribe(s);
        endfunction
    endclass

endpackage
