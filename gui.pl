% gui.pl
% Member 6: Interactive XPCE GUI for Hospital Medicine Delivery Robot

:- multifile user:file_search_path/2.
:- ( absolute_file_name(swi(xpce), PceDir,
                       [file_type(directory), access(read)])
   -> asserta(user:file_search_path(pce, PceDir))
   ; true
   ).
:- ( absolute_file_name(swi(xpce/prolog/lib), PceLib,
                       [file_type(directory), access(read)])
   -> asserta(user:file_search_path(library, PceLib))
   ; true
   ).

:- use_module(library(pce)).
:- use_module(library(pce_main)).
:- use_module(world).
:- use_module(movement).
:- use_module(medicine).
:- use_module(planner).

start_gui :-
    pce_loop(build_gui).

build_gui(_Argv) :-
    new(D, dialog('Hospital Medicine Delivery Robot - BFS Planner')),
    send(D, size, size(580, 520)),

    send(D, append, new(Title, text('Hospital Medicine Delivery Planner'))),
    send(Title, font, font(helvetica, bold, 16)),
    send(Title, colour, dark_blue),

    send(D, append, new(_, text('1. Add a new patient room connected to the corridor:'))),
    new(RoomGroup, dialog_group(room_group, group)),
    new(NewRoomInput, text_item('New Room Name', '')),
    send(NewRoomInput, length, 20),
    send(RoomGroup, append, NewRoomInput),

    send(D, append, new(_, text('2. Select the initial state and delivery target:'))),
    new(RobotMenu, menu('Robot Location', cycle)),
    findall(Place, place(Place), RobotPlaces),
    send_list(RobotMenu, append, RobotPlaces),
    send(D, append, RobotMenu),

    new(MedMenu, menu('Medicine Location', cycle)),
    findall(Place, medicine_place(Place), MedicinePlaces),
    send_list(MedMenu, append, MedicinePlaces),
    send(D, append, MedMenu),

    new(TargetMenu, menu('Target Patient Room', cycle)),
    findall(Room,
            (place(Room), Room \= pharmacy, Room \= corridor),
            TargetRooms),
    send_list(TargetMenu, append, TargetRooms),
    send(D, append, TargetMenu),

    send(RoomGroup, append, button('Add Room',
        message(@prolog, handle_add_room,
                NewRoomInput, RobotMenu, MedMenu, TargetMenu, D))),
    send(D, append, RoomGroup),

    new(BtnGroup, dialog_group(buttons, group)),
    send(BtnGroup, append, button('Compute & Replay Plan',
        message(@prolog, compute_and_display,
                RobotMenu?selection, MedMenu?selection,
                TargetMenu?selection, D))),
    send(BtnGroup, append, button('Reset',
        message(@prolog, reset_gui, RobotMenu, MedMenu, TargetMenu, D))),
    send(BtnGroup, append, button('Close',
        message(D, destroy))),
    send(D, append, BtnGroup),

    new(StatusText, text('Status: Ready. Select states or add a patient room.')),
    send(StatusText, name, status_label),
    send(StatusText, font, font(helvetica, bold, 11)),
    send(D, append, StatusText),

    new(OutputBox, view('Execution Plan & Final State', size(70, 14))),
    send(OutputBox, name, output_view),
    send(OutputBox, editable, @off),
    send(D, append, OutputBox),

    send(D, open).

handle_add_room(NewRoomInput, RobotMenu, MedMenu, TargetMenu, Dialog) :-
    get(NewRoomInput, selection, RawText),
    normalize_space(atom(Trimmed), RawText),
    downcase_atom(Trimmed, Room),
    get(Dialog, member, status_label, StatusLabel),
    (   (Room == '' ; memberchk(Room, [pharmacy, corridor, carried]))
    ->  send(StatusLabel, string, 'Status: Enter a valid patient room name.'),
        send(StatusLabel, colour, red)
    ;   place(Room)
    ->  send(StatusLabel, string, 'Status: That room already exists.'),
        send(StatusLabel, colour, dark_orange)
    ;   add_patient_room(Room),
        send(RobotMenu, append, Room),
        send(MedMenu, append, Room),
        send(TargetMenu, append, Room),
        send(NewRoomInput, selection, ''),
        format(string(Message),
               'Status: Added "~w". Select it in Target Patient Room to deliver there.',
               [Room]),
        send(StatusLabel, string, Message),
        send(StatusLabel, colour, dark_green)
    ).

compute_and_display(RobotLoc, MedLoc, TargetRoom, Dialog) :-
    get(Dialog, member, status_label, StatusLabel),
    get(Dialog, member, output_view, OutputView),
    send(OutputView, clear),
    InitState = state(RobotLoc, MedLoc),

    (   \+ valid_state(InitState)
    ->  send(StatusLabel, string, 'Status: INVALID INPUT STATE'),
        send(StatusLabel, colour, red),
        format(string(ErrMsg),
               'Error: ~w is not a valid initial state.~n~nRules:~n- Robot location must be pharmacy, corridor, or a registered patient room.~n- Medicine must be at pharmacy, carried, or in a registered patient room (not corridor).',
               [InitState]),
        send(OutputView, append, ErrMsg)
    ;   \+ set_target_room(TargetRoom)
    ->  send(StatusLabel, string, 'Status: Select a valid patient room as the target.'),
        send(StatusLabel, colour, red)
    ;   plan(InitState, Plan)
    ->  execute_plan(InitState, Plan, FinalState),
        send(StatusLabel, string, 'Status: Shortest Plan Found & Verified!'),
        send(StatusLabel, colour, dark_green),
        length(Plan, StepCount),
        format(string(Header),
               'Initial State : ~w~nTarget Room   : ~w~nTotal Steps   : ~w~n------------------------------------------~nAction Sequence:~n',
               [InitState, TargetRoom, StepCount]),
        send(OutputView, append, Header),
        display_steps(Plan, 1, OutputView),
        (   goal(FinalState) -> GoalStatus = 'ACHIEVED (true)' ; GoalStatus = 'NOT ACHIEVED' ),
        format(string(Footer),
               '------------------------------------------~nFinal State   : ~w~nGoal Check    : ~w~n',
               [FinalState, GoalStatus]),
        send(OutputView, append, Footer)
    ;   send(StatusLabel, string, 'Status: No delivery plan is available for this state.'),
        send(StatusLabel, colour, red)
    ).

display_steps([], _, OutputView) :-
    send(OutputView, append, '  (No actions needed - already at goal state)\n').
display_steps([Step], N, OutputView) :- !,
    format(string(Line), '  ~w. ~w~n', [N, Step]),
    send(OutputView, append, Line).
display_steps([Step | Rest], N, OutputView) :-
    format(string(Line), '  ~w. ~w~n', [N, Step]),
    send(OutputView, append, Line),
    N1 is N + 1,
    display_steps(Rest, N1, OutputView).

reset_gui(RobotMenu, MedMenu, TargetMenu, Dialog) :-
    send(RobotMenu, selection, pharmacy),
    send(MedMenu, selection, pharmacy),
    send(TargetMenu, selection, patient_room_3),
    set_target_room(patient_room_3),
    get(Dialog, member, status_label, StatusLabel),
    get(Dialog, member, output_view, OutputView),
    send(StatusLabel, string, 'Status: Ready. Select states or add a patient room.'),
    send(StatusLabel, colour, black),
    send(OutputView, clear).
