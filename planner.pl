% planner.pl
% Member 5: Unified transition relation and Breadth-First Search (BFS) planner

:- module(planner, [
    transition/3,
    plan/2
]).

:- use_module(world).
:- use_module(movement).
:- use_module(medicine).

% transition(CurrentState, Action, NextState)
transition(State, move(From, To), NextState) :-
    move(From, To, State, NextState).
transition(State, pick_up_medicine, NextState) :-
    pick_up_medicine(State, NextState).
transition(State, drop_medicine, NextState) :-
    drop_medicine(State, NextState).

% plan(InitialState, Plan)
% Validates InitialState and executes BFS with visited-state tracking.
plan(InitialState, Plan) :-
    valid_state(InitialState),
    bfs([[InitialState, []]], [InitialState], RevPlan),
    reverse(RevPlan, Plan).

% Base case: head of queue satisfies goal/1
bfs([[State, Path] | _], _, Path) :-
    goal(State), !.

% Recursive step: expand unvisited neighbors and enqueue at the back
bfs([[State, Path] | RestQueue], Visited, FinalPath) :-
    findall(
        [NextState, [Action | Path]],
        (
            transition(State, Action, NextState),
            \+ member(NextState, Visited)
        ),
        Children
    ),
    extract_states(Children, NewStates),
    append(Visited, NewStates, UpdatedVisited),
    append(RestQueue, Children, NextQueue),
    bfs(NextQueue, UpdatedVisited, FinalPath).

extract_states([], []).
extract_states([[S, _] | T], [S | Rest]) :-
    extract_states(T, Rest).
