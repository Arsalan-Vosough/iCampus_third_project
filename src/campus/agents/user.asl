// ═══════════════════════════════
// BELIEFS
// ═══════════════════════════════
// need_room/3 is asserted from campus.jcm (Cap, Time, Equipment)

// ═══════════════════════════════
// INITIAL GOAL
// ═══════════════════════════════
!book_room.

// ═══════════════════════════════
// PLANS
// ═══════════════════════════════

// Plan 1: send booking request to scheduler.
+!book_room : need_room(Cap, Time, Equip) <-
    .print("UserAgent: I need a room for ", Cap, " people at ", Time, " with ", Equip);
    .send(scheduler, achieve, find_room(Cap, Time, Equip)).

// Plan 2: handle the initial confirmation from the scheduler.
+room_confirmed(Room) [source(scheduler)] <-
    .print("UserAgent: Room ", Room, " confirmed. Booking complete.").

// Plan 3: handle re-allocation after the original room had a fault.
// This is the Scenario 4 path.
+room_replanned(NewRoom) [source(scheduler)] <-
    .print("UserAgent: Previous room had a fault. Re-allocated to ", NewRoom, ".").

// Plan 4: handle the case where no room is available at all.
+no_room_available [source(scheduler)] <-
    .print("UserAgent: No suitable room available. Will reschedule.").

// Plan 5: handle the case where no alternative is available after a fault.
+no_alternative_after_fault [source(scheduler)] <-
    .print("UserAgent: No alternative room available after the fault. Lecture cancelled.").
