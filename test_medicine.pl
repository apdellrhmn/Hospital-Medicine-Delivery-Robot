:- use_module(medicine).
:- use_module(world).
:- use_module(library(gensym)).
:- begin_tests(medicine).

test(pickup_at_pharmacy_succeeds) :-
    pick_up_medicine(state(pharmacy, pharmacy), state(pharmacy, carried)).

test(pickup_outside_pharmacy_fails, [fail]) :-
    pick_up_medicine(state(corridor, pharmacy), _).

test(pickup_from_patient_room_succeeds) :-
    pick_up_medicine(state(patient_room_3, patient_room_3), state(patient_room_3, carried)).

test(pickup_when_robot_and_medicine_apart_fails, [fail]) :-
    pick_up_medicine(state(pharmacy, patient_room_3), _).

test(drop_at_room3_succeeds) :-
    drop_medicine(state(patient_room_3, carried), state(patient_room_3, patient_room_3)).

test(drop_at_corridor_fails, [fail]) :-
    drop_medicine(state(corridor, carried), _).

test(goal_condition) :-
    goal(state(patient_room_3, patient_room_3)),
    goal(state(pharmacy, patient_room_3)),
    \+ goal(state(patient_room_3, carried)).

test(drop_and_goal_follow_selected_target) :-
    gensym(patient_room_test_, Room),
    add_patient_room(Room),
    setup_call_cleanup(
        set_target_room(Room),
        ( drop_medicine(state(Room, carried), state(Room, Room)),
          goal(state(Room, Room)),
          \+ drop_medicine(state(patient_room_3, carried), _)
        ),
        set_target_room(patient_room_3)).

test(corridor_cannot_be_selected_as_target, [fail]) :-
    set_target_room(corridor).

:- end_tests(medicine).
