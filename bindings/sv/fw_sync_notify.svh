// A crossing from sync code out to functions (semantics/processes.md,
// "Notify crossings"). The owning component's ``step()`` gives items; each
// subscriber (:sv:class:`fw_notify_if`) has ``notify`` called with every
// item, at the edge where it was given. Sync code never calls a
// subscriber itself, and never waits on one: nothing is buffered past the
// edge. A monitor uses it to report what it saw::
//
//     fw_sync_notify #(pkt_t) seen;
//     ...
//     seen = fw_sync_notify #(pkt_t)::create("seen", this);  // in build()
//     ...
//     function void step();  if (fire) seen.give(p); ...
//     ...
//     m.seen.subscribe(sb);                                 // in connect()
//
// :param T: the item type
class fw_sync_notify #(type T = bit) extends fw_object;

    typedef fw_sync_notify #(T) this_t;

    // Creates a crossing named ``name`` under ``parent``, its owner.
    //
    // :param name: the crossing's name
    // :param parent: the owning component
    // :returns: the crossing
    extern static function this_t create(string name, fw_object parent);

    // Sync side (``step()`` only). Gives ``t``, delivered to every
    // subscriber at this edge. At most one per edge (``FW-E-NOTIFY-MULTI``);
    // dropped while the owner's reset is asserted.
    //
    // :param t: the item
    extern function void give(input T t);

    // Adds ``s``; it gets each item from the next one on. Not from sync
    // code.
    //
    // :param s: the subscriber
    extern function void subscribe(input fw_notify_if #(T) s);

    // Removes ``s``; it gets no item after the current one. Not from sync
    // code.
    //
    // :param s: the subscriber
    extern function void unsubscribe(input fw_notify_if #(T) s);

endclass
