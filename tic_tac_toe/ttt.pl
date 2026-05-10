:- use_module(library(clpz)).
:- use_module(library(lists)).

:- op(920, fy, *). *_.

play_tic_tac_toe(Board0, Id, Board, EndGame) :-
    AdvId #= 1 - Id,
    if_(place(Board0, Board, Id),
        (   EndGame = win, play_tic_tac_toe_(Board, AdvId, EndGame)
        ;   EndGame = draw, play_tic_tac_toe_(Board, AdvId, EndGame)
        ;   EndGame = lose, play_tic_tac_toe_(Board, AdvId, EndGame)
        ),
        (
            Board = Board0,
            check_board(Board, Id, EndGame)
        )
    ),
    true.

adv_result(win, lose).
adv_result(lose, win).
adv_result(draw, draw).

play_tic_tac_toe_(Board0, Id, EndGame) :-
    AdvId #= 1 - Id,
    adv_result(EndGame, AdvEndGame),
    if_(place(Board0, Board, Id),
        (   check_board(Board, Id, Result),
            if_(Result = EndGame,
                true,
                (   Result = unknown,
                    play_tic_tac_toe_(Board, AdvId, AdvEndGame)
                )
            )
        ),
        check_board(Board, Id, EndGame)
    ).

check_board(Board, Id, EndGame) :-
    Board = [B0, B1, B2],
    AdvId #= 1 - Id,
    length(B0, 3),
    same_length(B0, B1),
    same_length(B1, B2),
    (   maplist(nonvar, B0), maplist(=(Id), B0), EndGame = win
    ;   maplist(nonvar, B1), maplist(=(Id), B1), EndGame = win
    ;   maplist(nonvar, B2), maplist(=(Id), B2), EndGame = win
    ;   maplist(nonvar, B0), maplist(=(AdvId), B0), EndGame = lose
    ;   maplist(nonvar, B1), maplist(=(AdvId), B1), EndGame = lose
    ;   maplist(nonvar, B2), maplist(=(AdvId), B2), EndGame = lose
    ;   transpose(Board, TBoard), check_board_(TBoard, Id, EndGame)
    ),
    true.
check_board_(Board, Id, EndGame) :-
    Board = [B0, B1, B2],
    AdvId #= 1 - Id,
    length(B0, 3),
    same_length(B0, B1),
    same_length(B1, B2),
    (   maplist(nonvar, B0), maplist(=(Id), B0), EndGame = win
    ;   maplist(nonvar, B1), maplist(=(Id), B1), EndGame = win
    ;   maplist(nonvar, B2), maplist(=(Id), B2), EndGame = win
    ;   maplist(nonvar, B0), maplist(=(AdvId), B0), EndGame = lose
    ;   maplist(nonvar, B1), maplist(=(AdvId), B1), EndGame = lose
    ;   maplist(nonvar, B2), maplist(=(AdvId), B2), EndGame = lose
    ;   (maplist(var, B0); maplist(var, B1); maplist(var, B2)), EndGame = unknown
    ;   maplist(nonvar, B0), maplist(nonvar, B1), maplist(nonvar, B2), EndGame = draw
    ),
    true.

place([B0|Bs], [C0|Cs], Id, true) :-
    (   move(B0, C0, Id, true), Bs = Cs
    ;   B0 = C0, place(Bs, Cs, Id, true)
    ).
place(B, B, _, false).

move([B|Bs0], [B|Bs], Id, true) :-
    move(Bs0, Bs, Id, true).
move([V|Bs], [Id|Bs], Id, true) :- var(V).
move(B, B, _, false).

play :-
    Board0 = [[_, _, _], [_, _, _], [_, _, _]],
    play(Board0, 0).

play(Board0, Id) :-
    write('Play'), nl,
    maplist(format:portray_clause, Board0),
    place(Board0, Board, Id, true),
    play_tic_tac_toe(Board0, Id, Board, win),
    AdvId #= 1 - Id,
    play(Board, AdvId).
