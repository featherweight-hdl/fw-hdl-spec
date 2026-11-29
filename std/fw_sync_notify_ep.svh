// The outside of a lowered :sv:class:`fw_sync_notify` (semantics/processes.md,
// "Lowering", "Notify crossings"): the function side of the crossing, on the
// ports a static front end gives the crossing's owner (``<x>_valid``,
// ``<x>_data`` in). Its own ``fw_sync_notify`` gives the item of each edge
// where ``valid`` is 1, so subscribers see it at the edge the lowered owner
// gave it, as in the class model::
//
//     fw_sync_notify_ep #(item_t) ne;  // dut.seen_* through fw_pin_bridge
//     ...
//     ne.subscribe(s);                 // as seen.subscribe(s)
//
// :param T: the item type
class fw_sync_notify_ep #(type T = bit) extends fw_component implements fw_step_if;
    typedef fw_sync_notify_ep #(T) this_t;
    `fw_component_param_utils(fw_sync_notify_ep)

    // The crossing's ports, from the owner.
    fw_input #(bit) valid;
    fw_input #(T)   data;

    // The crossing the subscribers are on.
    fw_sync_notify #(T) x;

    // Creates ``valid``, ``data`` and ``x``.
    virtual function void build();
        valid = fw_input #(bit)::create("valid", this);
        data  = fw_input #(T)::create("data", this);
        x     = fw_sync_notify #(T)::create("x", this);
    endfunction

    // Subscribes ``s``, as the crossing's ``subscribe``.
    function void subscribe(fw_notify_if #(T) s);
        x.subscribe(s);
    endfunction

    // Unsubscribes ``s``, as the crossing's ``unsubscribe``.
    function void unsubscribe(fw_notify_if #(T) s);
        x.unsubscribe(s);
    endfunction

    // Gives the item of an edge where ``valid`` is 1.
    virtual function void step();
        if (valid.read()) x.give(data.read());
    endfunction
endclass
