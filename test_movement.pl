:- use_module(movement).
:- use_module(medicine).
:- begin_tests(movement).

test(adjacent_move_preserves_medicine) :-
    move(pharmacy, corridor, state(pharmacy, pharmacy), state(corridor, pharmacy)),
    move(corridor, patient_room_3, state(corridor, carried), state(patient_room_3, carried)).

test(non_adjacent_move_fails, [fail]) :-
    move(pharmacy, patient_room_3, state(pharmacy, pharmacy), _).

test(replay_full_plan) :-
    Plan = [pick_up_medicine, move(pharmacy, corridor), move(corridor, patient_room_3), drop_medicine],
    execute_plan(state(pharmacy, pharmacy), Plan, FinalState),
    assertion(FinalState == state(patient_room_3, patient_room_3)),
    goal(FinalState).

:- end_tests(movement).
