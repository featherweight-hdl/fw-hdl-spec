// A crossing from sync code out to task code whose item the sync side
// *holds* for an operation window (fw-hdl docs/design/held-crossing.md).
// As :sv:class:`fw_from_sync`, but the item is not copied: a ``get``
// opens a window, ``done()`` (or the next ``get``) closes it, and while
// the window is open the sync side keeps the value it gave unchanged. The
// sync side sees the window as ``busy()``. Lowered, the crossing has no
// queue register: task code reads the giver's value in place::
//
//     fw_from_sync_held #(start_t) starts;
//     ...
//     task run();  starts.get(s); ... read s ...; starts.done(); ...
//     function void step();  if (go) void'(starts.give(cfg)); ...
//
// The giver's obligation (the value given does not change while
// ``busy()``) is a contract: for register-backed values, software must not
// write them while the operation runs. Task code must not write the item
// it got (FW-E-HELD-WRITE); copy a field to a local to update it.
//
// :param T: the item type
class fw_from_sync_held #(type T = bit) extends fw_object;

    typedef fw_from_sync_held #(T) this_t;

    // Creates a crossing named ``name`` under ``parent``, its owner.
    //
    // :param name: the crossing's name
    // :param parent: the owning component
    // :param depth: how many items it holds (1)
    // :returns: the crossing
    extern static function this_t create(string name, fw_object parent, int depth = 1);

    // Process side. Returns the oldest item, waiting for one, and opens
    // its window (closing an open one first).
    //
    // :param t: the item
    extern task get(output T t);

    // Process side. Closes the window the last ``get`` opened.
    extern function void done();

    // Sync side (``step()`` or ``comb()``). Whether there is room for an
    // item.
    //
    // :returns: 1 if ``give`` would succeed
    extern function bit ready();

    // Sync side (``step()`` or ``comb()``). Whether a ``get`` is waiting
    // with no item queued for it.
    //
    // :returns: 1 if a ``get`` is waiting
    extern function bit waiting();

    // Sync side (``step()`` or ``comb()``). Whether a window is open: the
    // value given last must not change.
    //
    // :returns: 1 from the ``get`` to ``done``
    extern function bit busy();

    // Sync side (``step()`` only). Gives ``t`` if there is room; a waiting
    // ``get`` returns at this edge.
    //
    // :param t: the item
    // :returns: 1 if ``t`` was given
    extern function bit give(input T t);

endclass
