% main.pl
% Member 1: Integration entry point and CLI demonstration runner

:- use_module(world).
:- use_module(movement).
:- use_module(medicine).
:- use_module(planner).

% Run all required demonstration queries and verify final states via execute_plan/3
demo :-
    set_target_room(patient_room_3),
    writeln('=== Hospital Medicine Delivery Robot - CLI Demo ==='),
    run_demo_case(state(pharmacy, pharmacy)),
    run_demo_case(state(corridor, pharmacy)),
    run_demo_case(state(corridor, carried)),
    run_demo_case(state(patient_room_3, patient_room_3)),
    writeln('--- Testing Invalid State Rejection ---'),
    (   plan(state(kitchen, pharmacy),_)
    ->  writeln('ERROR: Invalid state accepted!')
    ;   writeln('OK: state(kitchen, pharmacy) properly rejected.')
    ).

run_demo_case(InitState) :-
    format('~nInitial State : ~w~n', [InitState]),
    (   plan(InitState, Plan)
    ->  format('Shortest Plan : ~w~n', [Plan]),
        execute_plan(InitState, Plan, FinalState),
        format('Final State   : ~w~n', [FinalState]),
        (   goal(FinalState)
        ->  writeln('Goal Verified : YES')
        ;   writeln('Goal Verified : NO')
        )
    ;   writeln('Result        : Invalid initial state or no plan found.')
    ).
