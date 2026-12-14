% movement.pl
% Member 3: Bidirectional movement action and plan replay

:- module(movement, [
    move/4,
    execute_plan/3
]).

:- use_module(world).
:- use_module(medicine).

% move(From, To, CurrentState, NextState)
% Preconditions: CurrentState is valid, robot is at From, From and To are connected.
% Effect: Robot moves to To while MedicinePlace remains unchanged.
move(From, To, state(From, MedPlace), state(To, MedPlace)) :-
    valid_state(state(From, MedPlace)),
    connected(From, To).

% execute_plan(InitialState, Plan, FinalState)
% Replays a list of actions sequentially from InitialState to FinalState.
execute_plan(State, [], State) :-
    valid_state(State).

execute_plan(State, [Action | Rest], FinalState) :-
    apply_action(Action, State, NextState),
    execute_plan(NextState, Rest, FinalState).

% Internal dispatcher linking action terms to their transition predicates
apply_action(move(From, To), State, NextState) :-
    move(From, To, State, NextState).
apply_action(pick_up_medicine, State, NextState) :-
    medicine:pick_up_medicine(State, NextState).
apply_action(drop_medicine, State, NextState) :-
    medicine:drop_medicine(State, NextState).
