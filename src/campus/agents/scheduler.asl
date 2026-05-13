// ═══════════════════════════════
// BELIEFS
// ═══════════════════════════════
known_rooms([roomR101, roomR102, roomR103, roomR104]).
total_rooms(4).
pending_responses(0).
booking_confirmed(false).

// ═══════════════════════════════
// PLANS
// ═══════════════════════════════

// Plan 1: a user requests a room.
+!find_room(Cap, Time, Equip) [source(User)] <-
    .print("SchedulerAgent: Request from ", User,
           " -> ", Cap, " people, ", Time, ", ", Equip);
    -+pending_responses(0);
    -+booking_confirmed(false);
    -+total_rooms(4);
    +current_request(Cap, Time, Equip, User);
    .send(roomR101, achieve, check_room(Cap, Time, Equip));
    .send(roomR102, achieve, check_room(Cap, Time, Equip));
    .send(roomR103, achieve, check_room(Cap, Time, Equip));
    .send(roomR104, achieve, check_room(Cap, Time, Equip)).

// ───────────────────────────────────────────────────────────────────
// Scenario 4 plans come FIRST so they win when a replan is in progress.
// Both room_suitable plans are marked atomic so that two near-
// simultaneous "suitable" replies cannot both pass the booking_confirmed
// check and double-book.
// ───────────────────────────────────────────────────────────────────

// Plan 2 (replan): a room reports it is suitable during a replan.
@plan_replan_suitable[atomic]
+room_suitable(Room, _Cap, _Time, _Equip) [source(RoomAgent)]
    : faulty_room(_) & not booking_confirmed(true) <-
    .print("SchedulerAgent: Replacement found: ", Room, ".");
    -+booking_confirmed(true);
    +booked(Room);
    .send(RoomAgent, achieve, mark_booked(Room));
    ?current_request(_, _, _, User);
    .send(User, tell, room_replanned(Room));
    .print("SchedulerAgent: Replacement confirmed for ", Room, ".").

// Plan 3 (replan): a room reports it is NOT suitable during a replan.
+room_not_suitable(Room) [source(_RoomAgent)]
    : faulty_room(_) <-
    .print("SchedulerAgent: ", Room, " not suitable (replan).");
    ?pending_responses(N);
    N1 = N + 1;
    -+pending_responses(N1);
    ?total_rooms(Total);
    ?booking_confirmed(Confirmed);
    if (N1 >= Total & not Confirmed) {
        .print("SchedulerAgent: All alternatives refused.");
        ?current_request(_, _, _, User);
        .send(User, tell, no_alternative_after_fault)
    }.

// ───────────────────────────────────────────────────────────────────
// Initial-booking plans
// ───────────────────────────────────────────────────────────────────

// Plan 4: a room reports it is suitable during the initial booking.
@plan_initial_suitable[atomic]
+room_suitable(Room, _Cap, _Time, _Equip) [source(RoomAgent)] <-
    ?booking_confirmed(Confirmed);
    if (not Confirmed) {
        .print("SchedulerAgent: ", Room, " suitable. Confirming.");
        -+booking_confirmed(true);
        +booked(Room);
        .send(RoomAgent, achieve, mark_booked(Room));
        ?current_request(_, _, _, User);
        .send(User, tell, room_confirmed(Room));
        .print("SchedulerAgent: Booking confirmed for ", Room, ".")
    } else {
        .print("SchedulerAgent: ", Room,
               " also suitable but booking already done. Ignoring.")
    }.

// Plan 5: a room reports it is NOT suitable during the initial booking.
+room_not_suitable(Room) [source(_RoomAgent)] <-
    .print("SchedulerAgent: ", Room, " not suitable.");
    ?pending_responses(N);
    N1 = N + 1;
    -+pending_responses(N1);
    ?total_rooms(Total);
    ?booking_confirmed(Confirmed);
    if (N1 >= Total & not Confirmed) {
        .print("SchedulerAgent: All rooms checked. No suitable room.");
        ?current_request(_, _, _, User);
        .send(User, tell, no_room_available)
    }.

// ───────────────────────────────────────────────────────────────────
// Scenario 4 trigger: a room informs us of a fault.
// ───────────────────────────────────────────────────────────────────

// Plan 6: a fault arrives. Revise beliefs, reset counters,
//         clear stale room replies so the re-broadcast generates fresh
//         +room_suitable / +room_not_suitable events,
//         then broadcast to the remaining rooms only.
+fault(Room, Equipment) [source(_RoomAgent)] <-
    .print("SchedulerAgent: FAULT reported on ", Room,
           " (", Equipment, "). Replanning.");
    -booked(Room);
    -+booking_confirmed(false);
    -+pending_responses(0);
    -+total_rooms(3);
    +faulty_room(Room);
    .abolish(room_suitable(_,_,_,_));
    .abolish(room_not_suitable(_));
    ?current_request(Cap, Time, Equip, User);
    !broadcast_replan(Cap, Time, Equip, Room).

// Plan 7: send check_room to every known room except the faulty one.
// Since room_id == agent name now, the comparisons compare like to like.
+!broadcast_replan(Cap, Time, Equip, Excluded) <-
    if (Excluded \== roomR101) { .send(roomR101, achieve, check_room(Cap, Time, Equip)) };
    if (Excluded \== roomR102) { .send(roomR102, achieve, check_room(Cap, Time, Equip)) };
    if (Excluded \== roomR103) { .send(roomR103, achieve, check_room(Cap, Time, Equip)) };
    if (Excluded \== roomR104) { .send(roomR104, achieve, check_room(Cap, Time, Equip)) }.
