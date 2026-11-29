// A subscriber of a :sv:class:`fw_sync_notify` (semantics/processes.md,
// "Notify crossings"): a scoreboard, a coverage collector, a checker.
// ``notify`` is called with each item the crossing's owner gives, at the
// edge where it gives it, after the edge's registers update and before the
// task code waiting on the edge resumes. It reads and writes no signal; it
// may write fields and use the process side of a task-sync crossing
// (``try_put``, ``try_get``).
//
// :param T: the item type
interface class fw_notify_if #(type T = bit);

    // Called with each item given.
    //
    // :param t: the item
    pure virtual function void notify(input T t);

endclass
