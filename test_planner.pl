:- use_module(planner).
:- use_module(movement).
:- use_module(medicine).
:- use_module(world).
:- use_module(library(gensym)).
:- begin_tests(planner).

test(query_1_pharmacy_pharmacy) :-
    plan(state(pharmacy, pharmacy), Plan),
    assertion(Plan == [pick_up_medicine, move(pharmacy, corridor), move(corridor, patient_room_3), drop_medicine]),
    execute_plan(state(pharmacy, pharmacy), Plan, Final),
    goal(Final).

test(query_2_corridor_pharmacy) :-
    plan(state(corridor, pharmacy), Plan),
    assertion(Plan == [move(corridor, pharmacy), pick_up_medicine, move(pharmacy, corridor), move(corridor, patient_room_3), drop_medicine]),
    execute_plan(state(corridor, pharmacy), Plan, Final),
    goal(Final).

test(query_3_corridor_carried) :-
    plan(state(corridor, carried), Plan),
    assertion(Plan == [move(corridor, patient_room_3), drop_medicine]),
    execute_plan(state(corridor, carried), Plan, Final),
    goal(Final).

test(already_at_goal) :-
    plan(state(patient_room_3, patient_room_3), Plan),
    assertion(Plan == []).

test(invalid_start_rejected, [fail]) :-
    plan(state(unknown_room, pharmacy), _).

test(plan_to_dynamically_added_room) :-
    gensym(patient_room_test_, Room),
    add_patient_room(Room),
    setup_call_cleanup(
        set_target_room(Room),
        ( plan(state(pharmacy, pharmacy), Plan),
          execute_plan(state(pharmacy, pharmacy), Plan, Final),
          assertion(Final == state(Room, Room)),
          goal(Final)
        ),
        set_target_room(patient_room_3)).

test(medicine_in_other_room_is_collected_and_delivered) :-
    gensym(patient_room_test_, Room),
    add_patient_room(Room),
    setup_call_cleanup(
        set_target_room(Room),
        ( plan(state(patient_room_3, patient_room_3), Plan),
          execute_plan(state(patient_room_3, patient_room_3), Plan, Final),
          assertion(Final == state(Room, Room)),
          goal(Final)
        ),
        set_target_room(patient_room_3)).

:- end_tests(planner).
