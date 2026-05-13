# Smart Campus Space Coordination System (JaCaMo)

Third project for TIES454 Agent Technologies for Developers.
Built on the **JaCaMo** platform (Jason + CArtAgO) and implements two
scenarios from the GAIA design:

1. **Scenario 1 - Normal lecture room allocation** (happy path)
2. **Scenario 4 - Equipment fault and re-planning** (non-trivial: uncertainty + multi-step planning)

## Files

```
iCampus_third_project/
  build.gradle, settings.gradle, gradle.properties   - Gradle build (from the team repo)
  Dockerfile                                         - one-command run with no local install
  src/
    campus.jcm                                       - MAS configuration
    campus/agents/
      user.asl                                       - the lecturer asking for a room
      scheduler.asl                                  - central coordinator
      room.asl                                       - per-room agent
      fault_reporter.asl                             - injects an equipment fault (NEW)
  screenshots/                                       - figures used in the report
  Project_Report.pdf, Project_Report.docx            - deliverable report (two formats)
  README.md
```

## How to run

You have three options, from easiest to most powerful.

### Option A - Docker (no install required)

You only need Docker installed.

```
docker build -t icampus .
docker run --rm icampus
```

The image bundles Java 17 and Gradle. The first build takes 1-2 minutes
while it downloads JaCaMo and Jason from Maven. The container runs in
**headless mode**, so the MAS Console window does not open, but every
agent print still appears on stdout. You will see Scenario 1 unfold,
then 15 seconds later Scenario 4. Press Ctrl-C to stop.

If you want to keep the container running and watch in real time:

```
docker build -t icampus .
docker run --rm -it icampus | tee run.log
```

### Option B - Local Java install (gives you the GUI)

Needed only if you want to capture fresh Mind Inspector / MAS Console
screenshots yourself.

1. Install Java 17 from <https://adoptium.net/> (free, one-click).
2. Install Gradle 8.x from <https://gradle.org/install/> (or use SDKMAN, Homebrew, etc).
3. Open a terminal in this directory and run:

```
gradle runMas --no-configuration-cache
```

The MAS Console window will open and the two scenarios run inside it.
Use the "Mind Inspector" button on the toolbar to inspect any agent's
belief base.

### Option C - Use your group member's existing setup

If your group member already has the project running on her machine,
the only files you need to drop into her local copy of the repo are:

- `src/campus.jcm`                                  (replaces hers)
- `src/campus/agents/user.asl`                      (replaces hers)
- `src/campus/agents/scheduler.asl`                 (replaces hers)
- `src/campus/agents/room.asl`                      (replaces hers)
- `src/campus/agents/fault_reporter.asl`            (new file)

Then run `gradle runMas` exactly as before. None of the gradle / build
files need to be touched.

## Changes from the original team repository

The starting point was the JaCaMo project at
[github.com/epnoori-blip/Autonomous-Room-Booking-MAS](https://github.com/epnoori-blip/Autonomous-Room-Booking-MAS),
which implements Scenario 1 with two rooms. The brief asks for two
scenarios with at least one carrying non-trivial decision making.
The following changes meet that bar without expanding the agent set:

### `campus.jcm`

* Added `roomR102` (capacity 30, whiteboard) and `roomR104` (capacity 70, projector)
  so the replan has a viable alternative.
* Added the `fault_reporter` agent to drive Scenario 4.

### `user.asl`

* Removed `.wait(3800000)` in the `+room_confirmed` plan, which was a 63-minute pause.
* Added `+room_replanned(NewRoom)` handler for the Scenario 4 path.
* Added `+no_alternative_after_fault` for the no-replacement edge case.

### `scheduler.asl`

* Bumped the belief base to four rooms.
* Added `+fault(Room, Equipment)` perception plan that retracts the
  broken booking and triggers a replan.
* Added `!broadcast_replan/4` helper that sends `check_room` to every
  known room except the faulty one.
* Added a guarded `+room_suitable` plan that fires only during a replan
  (`: faulty_room(_) & not booking_confirmed(true)`) so the same
  triggering event produces `room_replanned` for the user instead of a
  fresh `room_confirmed`. Declared first so Jason picks it first.
* `+room_not_suitable` now branches on `faulty_room(_)` to reply
  `no_alternative_after_fault` instead of `no_room_available` during a
  replan.

### `room.asl`

* The `Time` argument is now forwarded into `room_suitable/4` instead
  of the hardcoded `"10:00"`.
* `+!mark_booked` uses `-+status(occupied)` (atomic replace).
* Added `+!report_fault(Equipment)`: flips `status` to `faulty` and
  notifies the scheduler.

### `fault_reporter.asl` (new file)

* Waits 15 seconds (so the initial booking is done first) and then
  sends `achieve report_fault(projector)` to `roomR103`. Mirrors the
  role the `FaultReporter` Java class played in the JADE second project.

## Reading the report

`Project_Report.pdf` is the deliverable; `Project_Report.docx` is the
same content in editable Word form (use it if you want to drop in
fresh screenshots before submission).
