# Hospital Medicine Delivery Robot (Prolog & XPCE GUI)

A Logic Programming project implemented in **SWI-Prolog** using **Breadth-First Search (BFS)** with visited-state tracking to compute shortest medicine delivery plans in a hospital environment, complete with a **PLUnit** test suite and an **XPCE** graphical interface.

## 1. Prerequisites & Installation

- Install **SWI-Prolog** (which includes `library(pce)` / XPCE by default on Windows, macOS, and Linux `swi-prolog-x`).
- Verify installation in terminal:

  ```bash
  swipl --version
  ```

## 2. Project Structure

- `world.pl` - Hospital locations, bidirectional edges, dynamic patient-room addition, and `valid_state/1`.
- `movement.pl` - `move/4` action and `execute_plan/3` plan replay engine.
- `medicine.pl` - `pick_up_medicine/2`, `drop_medicine/2`, and configurable delivery targets.
- `planner.pl` - Unified `transition/3` and BFS `plan/2` with visited list.
- `main.pl` - Integrated loader and `demo/0` CLI runner.
- `gui.pl` - Interactive XPCE desktop interface (`start_gui/0`).
- `test_*.pl` - Automated PLUnit test suites for each module.

## 3. Running the Application

### CLI Demonstration

```bash
swipl -s main.pl -g demo -t halt
```

### Interactive XPCE GUI

```bash
swipl -s gui.pl -g start_gui -t halt
```

The GUI lets you add patient rooms connected to the corridor. Added rooms become valid robot locations, medicine locations, and delivery targets. Medicine cannot be placed in the corridor.

### Running Automated Unit Tests

```bash
swipl -s test_world.pl -g run_tests -t halt
swipl -s test_movement.pl -g run_tests -t halt
swipl -s test_medicine.pl -g run_tests -t halt
swipl -s test_planner.pl -g run_tests -t halt
```
