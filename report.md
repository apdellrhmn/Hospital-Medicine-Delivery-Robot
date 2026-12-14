# report

# Project Report: Hospital Medicine Delivery Robot

## 1. Problem Scenario & World Map

The robot transports medicine from the pharmacy through the corridor to a patient room. Patient rooms can be added at runtime; each new room connects to the corridor:

`[pharmacy] <---> [corridor] <---> [patient_room_3]`

- **State Representation:** `state(RobotPlace, MedicinePlace)` where `RobotPlace` is any registered location and `MedicinePlace` is `pharmacy`, `carried`, or a registered patient room. Medicine cannot be placed in the corridor.
- **Goal State:** `goal(state(_, TargetRoom))`, where `TargetRoom` is the currently selected delivery room (default: `patient_room_3`).
- **Dynamic Rooms:** `add_patient_room/1` registers a patient room, adds it as a valid medicine location, and connects it to the corridor.

## 2. Action Specifications (Preconditions & Effects)

1. `move(From, To, state(From, Med), state(To, Med))`: Requires `valid_state/1` and `connected(From, To)`. Updates robot location while preserving medicine status.
2. `pick_up_medicine(state(Room, Room), state(Room, carried))`: Requires the robot and the medicine to be in the same valid medicine location (`pharmacy` or any patient room, never `carried`). Transitions medicine to `carried`. This allows the planner to start from any valid state, including medicine left in a different patient room.
3. `drop_medicine(state(Room, carried), state(Room, Room))`: Requires the robot to be at the selected target room while carrying medicine. Satisfies `goal/1`.

## 3. Search Strategy (BFS with Visited Tracking)

`plan/2` validates the initial state and runs Breadth-First Search (`bfs/3`) over a FIFO queue of `[State, ReversedActionPath]` pairs. Because every transition has unit cost and visited states are recorded in `Visited`, BFS guarantees termination without cycles and returns a shortest action sequence.

## 4. Demonstration Query Results

1. **Query 1:** `?- plan(state(pharmacy, pharmacy), Plan).`
    - **Plan:** `[pick_up_medicine, move(pharmacy, corridor), move(corridor, patient_room_3), drop_medicine]`
    - **Replayed Final State:** `state(patient_room_3, patient_room_3)` (`goal/1` = true)
2. **Query 2:** `?- plan(state(corridor, pharmacy), Plan).`
    - **Plan:** `[move(corridor, pharmacy), pick_up_medicine, move(pharmacy, corridor), move(corridor, patient_room_3), drop_medicine]`
    - **Replayed Final State:** `state(patient_room_3, patient_room_3)` (`goal/1` = true)
3. **Query 3:** `?- plan(state(corridor, carried), Plan).`
    - **Plan:** `[move(corridor, patient_room_3), drop_medicine]`
    - **Replayed Final State:** `state(patient_room_3, patient_room_3)` (`goal/1` = true)
4. **Already at Goal:** `?- plan(state(patient_room_3, patient_room_3), []).` succeeds with empty plan `[]`.
5. **Medicine in another room:** after `add_patient_room(icu_1)` and `set_target_room(icu_1)`, `?- plan(state(patient_room_3, patient_room_3), Plan).` gives `[pick_up_medicine, move(patient_room_3, corridor), move(corridor, icu_1), drop_medicine]`.
6. **Invalid Input:** `?- plan(state(unknown_ward, pharmacy), _).` fails cleanly.

## 5. Team Work Allocation

- **Member 1 (Integration & Documentation):** Authored `main.pl`, `README.md`, and `report.md`; integrated all modules and verified end-to-end execution.
- **Member 2 (World & State):** Authored `world.pl` and `test_world.pl`; modeled hospital topology and state constraints.
- **Member 3 (Movement & Replay):** Authored `movement.pl` and `test_movement.pl`; implemented bidirectional `move/4` and plan verifier `execute_plan/3`.
- **Member 4 (Medicine & Goal):** Authored `medicine.pl` and `test_medicine.pl`; implemented pickup/delivery rules and `goal/1`.
- **Member 5 (BFS Planner):** Authored `planner.pl` and `test_planner.pl`; built `transition/3` and cycle-free BFS `plan/2`.
- **Member 6 (XPCE GUI & Slides):** Authored `gui.pl` and `test_gui.md`; built interactive state selector, plan viewer, invalid-input handler, and presentation verification notes.
