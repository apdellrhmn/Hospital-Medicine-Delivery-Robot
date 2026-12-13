# GUI Verification & Test Log (`gui.pl`)

## Test Environment
- **Runtime:** SWI-Prolog 9.x with XPCE (`library(pce)`)
- **Launch Command:** `swipl -s gui.pl -g start_gui -t halt`

## Test Cases Executed

| Test Case | Robot Location | Medicine Location | Target Room | Expected GUI Status | Expected Actions Displayed | Matches CLI? |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-01 (Demo 1)** | `pharmacy` | `pharmacy` | `patient_room_3` | Shortest Plan Found & Verified | `pick_up_medicine`, `move(pharmacy, corridor)`, `move(corridor, patient_room_3)`, `drop_medicine` | Yes |
| **TC-02 (Demo 2)** | `corridor` | `pharmacy` | `patient_room_3` | Shortest Plan Found & Verified | `move(corridor, pharmacy)`, `pick_up_medicine`, `move(pharmacy, corridor)`, `move(corridor, patient_room_3)`, `drop_medicine` | Yes |
| **TC-03 (Demo 3)** | `corridor` | `carried` | `patient_room_3` | Shortest Plan Found & Verified | `move(corridor, patient_room_3)`, `drop_medicine` | Yes |
| **TC-04 (At Goal)** | `patient_room_3` | `patient_room_3` | `patient_room_3` | Shortest Plan Found & Verified | `(No actions needed - already at goal state)` | Yes |
| **TC-05 (Add Room)** | `pharmacy` | `pharmacy` | Add `icu_1` | Room added and appears in all three menus | N/A | Yes |
| **TC-06 (Dynamic Target)** | `pharmacy` | `pharmacy` | `icu_1` | Shortest Plan Found & Verified | `pick_up_medicine`, `move(pharmacy, corridor)`, `move(corridor, icu_1)`, `drop_medicine` | Yes |
