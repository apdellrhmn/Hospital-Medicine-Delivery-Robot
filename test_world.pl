:- use_module(world).
:- use_module(library(gensym)).
:- begin_tests(world).

test(valid_places) :-
    place(pharmacy),
    place(corridor),
    place(patient_room_3).

test(unknown_place_fails, [fail]) :-
    place(cafeteria).

test(connectivity_bidirectional) :-
    connected(pharmacy, corridor),
    connected(corridor, pharmacy),
    connected(corridor, patient_room_3),
    connected(patient_room_3, corridor).

test(non_adjacent_fails, [fail]) :-
    connected(pharmacy, patient_room_3).

test(valid_states) :-
    valid_state(state(pharmacy, pharmacy)),
    valid_state(state(corridor, carried)),
    valid_state(state(patient_room_3, patient_room_3)).

test(invalid_medicine_in_corridor, [fail]) :-
    valid_state(state(corridor, corridor)).

test(add_patient_room_registers_valid_connected_room) :-
    gensym(patient_room_test_, Room),
    add_patient_room(Room),
    place(Room),
    medicine_place(Room),
    connected(corridor, Room),
    connected(Room, corridor),
    valid_state(state(Room, Room)).

test(corridor_is_not_a_medicine_location, [fail]) :-
    medicine_place(corridor).

test(reserved_location_cannot_be_added_as_room, [fail]) :-
    add_patient_room(carried).

:- end_tests(world).
