% medicine.pl
% Member 4: Medicine pickup/drop actions and goal condition

:- module(medicine, [
    pick_up_medicine/2,
    drop_medicine/2,
    goal/1,
    target_room/1,
    set_target_room/1
]).

:- use_module(world).
:- dynamic target_room/1.

target_room(patient_room_3).

set_target_room(Room) :-
    medicine_place(Room),
    Room \= pharmacy,
    Room \= corridor,
    Room \= carried,
    retractall(target_room(_)),
    assertz(target_room(Room)).

pick_up_medicine(state(Room, Room), state(Room, carried)) :-
    medicine_place(Room),
    Room \= carried.

drop_medicine(state(Room, carried), state(Room, Room)) :-
    target_room(Room).

goal(state(RobotPlace, Room)) :-
    place(RobotPlace),
    target_room(Room).
