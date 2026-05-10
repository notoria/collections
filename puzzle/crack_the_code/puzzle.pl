:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(lists)).


correct_one([A, B, C]) :-
    A #= 6, B #\= 8, C #\= 2.
correct_one([A, B, C]) :-
    A #\= 6, B #= 8, C #\= 2.
correct_one([A, B, C]) :-
    A #\= 6, B #\= 8, C #= 2.

wrong_place_one([A, B, C]) :-
    A in 1\/4,
    maplist(#\=(B), [6, 1, 4]),
    maplist(#\=(C), [6, 1, 4]).
wrong_place_one([A, B, C]) :-
    B in 6\/4,
    maplist(#\=(C), [6, 1, 4]),
    maplist(#\=(A), [6, 1, 4]).
wrong_place_one([A, B, C]) :-
    C in 6\/1,
    maplist(#\=(A), [6, 1, 4]),
    maplist(#\=(B), [6, 1, 4]).

wrong_place_two([A, B, C]) :-
    select(E, [A, B, C], R),
    maplist(#\=, [A, B, C], [2, 0, 6]), % wrong place
    maplist(#\=(E), [2, 0, 6]),
    R ins 2\/0\/6.

all_wrong([A, B, C]) :-
    maplist(#\=(A), [7, 3, 8]),
    maplist(#\=(B), [7, 3, 8]),
    maplist(#\=(C), [7, 3, 8]).

wrong_place_one2([A, B, C]) :-
    A in 8\/0,
    maplist(#\=(B), [7, 8, 0]),
    maplist(#\=(C), [7, 8, 0]).
wrong_place_one2([A, B, C]) :-
    B in 7\/0,
    maplist(#\=(C), [7, 8, 0]),
    maplist(#\=(A), [7, 8, 0]).
wrong_place_one2([A, B, C]) :-
    C in 7\/8,
    maplist(#\=(A), [7, 8, 0]),
    maplist(#\=(B), [7, 8, 0]).

test(Vs) :-
    Vs = [A, B, C],
    Vs ins 0..9,
    correct_one(Vs),
    wrong_place_one(Vs),
    wrong_place_two(Vs),
    wrong_place_one2(Vs),
    all_wrong(Vs).
