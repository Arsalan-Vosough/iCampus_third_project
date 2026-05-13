// ═══════════════════════════════
// BELIEFS
// ═══════════════════════════════
target_equipment(projector).
delay_ms(15000).

// ═══════════════════════════════
// INITIAL GOAL
// ═══════════════════════════════
!inject_fault.

// ═══════════════════════════════
// PLANS
// ═══════════════════════════════
// After the delay, ask the scheduler which room is currently booked,
// and inject a fault into that one. This makes the demo robust to
// which of r103 / r104 happens to win the initial broadcast.
+!inject_fault : delay_ms(D) & target_equipment(E) <-
    .print("FaultReporter: Waiting ", D, " ms before injecting fault.");
    .wait(D);
    .send(scheduler, askOne, booked(B), Reply, 3000);
    !on_reply(Reply, E).

// First plan matches when askOne returned a booking.
+!on_reply(booked(BookedRoom), E) <-
    .print("FaultReporter: Injecting equipment fault: ", BookedRoom, " / ", E, ".");
    .send(BookedRoom, achieve, report_fault(E)).

// Catch-all: askOne returned 'false' (no booking found).
+!on_reply(_, _) <-
    .print("FaultReporter: No booking found; nothing to fault.").
