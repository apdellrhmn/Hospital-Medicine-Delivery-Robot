% world.pl
% Member 2: World topology and state validation

:- module(world, [
    place/1,
    medicine_place/1,
    connected/2,
    carrying/1,
    valid_state/1,
    add_patient_room/1
]).

:- dynamic place/1.
:- dynamic medicine_place/1.
:- dynamic edge/2.

% Valid robot locations
place(pharmacy).
place(corridor).
place(patient_room_3).

% Valid medicine locations (corridor is excluded per specification)
medicine_place(pharmacy).
medicine_place(carried).
medicine_place(patient_room_3).

% Bidirectional hallway connections
edge(pharmacy, corridor).
edge(corridor, patient_room_3).

connected(X, Y) :- edge(X, Y).
connected(X, Y) :- edge(Y, X).

add_patient_room(Room) :-
    atom(Room),
    Room \= '',
    Room \= pharmacy,
    Room \= corridor,
    Room \= carried,
    \+ place(Room),
    assertz(place(Room)),
    assertz(medicine_place(Room)),
    assertz(edge(corridor, Room)).

% Helper predicate indicating medicine is being carried
carrying(state(_, carried)).

% State validation: state(RobotPlace, MedicinePlace)
valid_state(state(RobotPlace, MedicinePlace)) :-
    place(RobotPlace),
    medicine_place(MedicinePlace).
