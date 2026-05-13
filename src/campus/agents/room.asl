// ═══════════════════════════════
// BELIEFS (from campus.jcm)
//   room_id(...), capacity(...), has_equipment(...), status(...)
// ═══════════════════════════════

// ═══════════════════════════════
// PLANS
// ═══════════════════════════════

// Plan 1: respond to a check_room request from the scheduler.
+!check_room(Cap, Time, Equip) [source(Scheduler)] <-
    .my_name(Me);
    ?room_id(RoomID);
    ?capacity(RoomCap);
    ?status(Status);
    .print(Me, ": Checking -> capacity=", RoomCap,
           " needed=", Cap, " status=", Status);
    !evaluate_room(Cap, Time, Equip, RoomID, RoomCap, Status, Scheduler).

// Plan 2: room IS suitable (available, capacity OK, equipment present).
// The forwarded Time keeps the message consistent with the request.
+!evaluate_room(Cap, Time, Equip, RoomID, RoomCap, available, Scheduler)
    : RoomCap >= Cap & has_equipment(Equip) <-
    .my_name(Me);
    .print(Me, ": Room ", RoomID, " SUITABLE.");
    .send(Scheduler, tell, room_suitable(RoomID, Cap, Time, Equip)).

// Plan 3: room is NOT suitable (any failing condition lands here).
+!evaluate_room(Cap, Time, Equip, RoomID, RoomCap, Status, Scheduler) <-
    .my_name(Me);
    .print(Me, ": Room ", RoomID, " NOT suitable. ",
           "capacity=", RoomCap, " needed=", Cap, " status=", Status);
    .send(Scheduler, tell, room_not_suitable(RoomID)).

// Plan 4: scheduler tells us to commit the booking.
+!mark_booked(Room) <-
    .my_name(Me);
    -+status(occupied);
    .print(Me, ": Room ", Room, " marked as OCCUPIED.").

// ───────────────────────────────────────────────────────────────────
// Scenario 4 additions
// ───────────────────────────────────────────────────────────────────

// Plan 5: a fault has been reported. Update own status and forward to the scheduler.
+!report_fault(Equipment) [source(_Reporter)] <-
    .my_name(Me);
    ?room_id(RoomID);
    -+status(faulty);
    .print(Me, ": EQUIPMENT FAULT (", Equipment, "). Status -> faulty.");
    .send(scheduler, tell, fault(RoomID, Equipment)).
