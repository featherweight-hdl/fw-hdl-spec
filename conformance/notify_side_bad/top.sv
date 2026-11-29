// FW-E-XING-SIDE and FW-E-XING-COMB (N1), on the crossing: x given from
// task code (c's run()), y given in a comb block, z subscribed from a step
// block.
`timescale 1ns/1ps
`include "fw_hdl_macros.svh"

package scenario;
    import fw_hdl_pkg::*;
    `include "test_proc.svh"

    class sub implements fw_notify_if #(bit [7:0]);
        virtual function void notify(input bit [7:0] t);
        endfunction
    endclass

    class xc extends fw_component implements fw_step_if, fw_run_if;
        `fw_component_utils(xc)
        fw_sync_notify #(bit [7:0]) x, y, z;
        fw_output #(bit) o;
        sub s;
        virtual function void build();
            x = fw_sync_notify #(bit [7:0])::create("x", this);
            y = fw_sync_notify #(bit [7:0])::create("y", this);
            z = fw_sync_notify #(bit [7:0])::create("z", this);
            o = fw_output #(bit)::create("o", this);
            s = new;
        endfunction
        `fw_comb(look)
        function void look();
            y.give(8'd1);
            o.write(1);
        endfunction
        virtual function void step();
            z.subscribe(s);
        endfunction
        virtual task run();
            x.give(8'd1);
        endtask
    endclass

    class top extends test_proc_top;
        `fw_component_utils(top)
        xc c;
        virtual function void build();
            super.build();
            c = xc::create("c", this);
        endfunction
    endclass

endpackage
