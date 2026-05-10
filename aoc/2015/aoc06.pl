:- use_module(library(debug)).
:- use_module(library(between)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

line([L]) --> [L], { dif(L, '\n') }.
line([L|Ls]) --> [L], { dif(L, '\n') },  line(Ls).

lines([]) --> [].
lines([L]) --> line(L).
lines([L|Ls]) --> line(L), "\n", lines(Ls).

... --> [].
... --> [_], ... .

last([L], L).
last([_|Ls], L) :-
    last(Ls, L).

on(_, 1).
off(_, 0).
toggle(1, 0).
toggle(0, 1).

set_x([], _, _, _, _, _, _, []).
set_x([M0|Ms0], G, A0, A1, B0, B1, N0, [M|Ms]) :-
    N1 is N0 + 1,
    (   between(A0, A1, N0) ->
        set_y(M0, G, A0, A1, B0, B1, N0, 0, M)
    ;   M = M0
    ),
    set_x(Ms0, G, A0, A1, B0, B1, N1, Ms).

set_y([], _, _, _, _, _, _, _, []).
set_y([M0|Ms0], G, A0, A1, B0, B1, N0, P0, [M|Ms]) :-
    between(A0, A1, N0), % Not really useful.
    P1 is P0 + 1,
    (   between(B0, B1, P0) ->
        call(G, M0, M)
    ;   M = M0
    ),
    set_y(Ms0, G, A0, A1, B0, B1, N0, P1, Ms).

switch(M, [M]) --> [].
switch(M0, [M0|Ms]) -->
    [Inst],
    { phrase(("turn ", seq(B), " ", seq(X0), ",", seq(Y0), " through ", seq(X1), ",", seq(Y1)), Inst) },
    %{ format("turn: ~q ~q ~q ~q ~q\n", [B, X0, Y0, X1, Y1]) },
    {   number_chars(A0, X0),
        number_chars(A1, X1),
        number_chars(B0, Y0),
        number_chars(B1, Y1),
        atom_chars(G, B),
        same_length(M0, M),
        maplist(same_length(M0), M),
        writeq(G), nl,
        set_x(M0, G, A0, A1, B0, B1, 0, M)
    },
    switch(M, Ms).
switch(M0, [M0|Ms]) -->
    [Inst],
    { phrase(("toggle ", seq(X0), ",", seq(Y0), " through ", seq(X1), ",", seq(Y1)), Inst) },
    %{ format("toggle: ~q ~q ~q ~q\n", [X0, Y0, X1, Y1]) },
    {   number_chars(A0, X0),
        number_chars(A1, X1),
        number_chars(B0, Y0),
        number_chars(B1, Y1),
        same_length(M0, M),
        maplist(same_length(M0), M),
        writeq(toggle), nl,
        set_x(M0, toggle, A0, A1, B0, B1, 0, M)
        %maplist(portray_clause, M)
    },
    fswitch(M, Ms).

apply(G0, G1, G, [X, Y]-V, [X, Y]-W) :-
    (   call(G0, X), call(G1, Y) ->
        call(G, V, W)
    ;   W = V
    ).

fswitch(M, [M]) --> [].
fswitch(M0, [M0|Ms]) -->
    [Inst],
    { phrase(("turn ", seq(B), " ", seq(X0), ",", seq(Y0), " through ", seq(X1), ",", seq(Y1)), Inst) },
    %{ format("turn: ~q ~q ~q ~q ~q\n", [B, X0, Y0, X1, Y1]) },
    {   number_chars(A0, X0),
        number_chars(A1, X1),
        number_chars(B0, Y0),
        number_chars(B1, Y1),
        atom_chars(G, B),
        writeq(G), nl,
        same_length(M0, M),
        maplist(apply(between(A0, A1), between(B0, B1), G), M0, M)
    },
    fswitch(M, Ms).
fswitch(M0, [M0|Ms]) -->
    [Inst],
    { phrase(("toggle ", seq(X0), ",", seq(Y0), " through ", seq(X1), ",", seq(Y1)), Inst) },
    %{ format("toggle: ~q ~q ~q ~q\n", [X0, Y0, X1, Y1]) },
    {   number_chars(A0, X0),
        number_chars(A1, X1),
        number_chars(B0, Y0),
        number_chars(B1, Y1),
        writeq(toggle), nl,
        same_length(M0, M),
        maplist(apply(between(A0, A1), between(B0, B1), toggle), M0, M)
    },
    fswitch(M, Ms).


slow_answer(1) :-
    phrase_from_file(lines(Ls), 'inputs/input06'),
    length(M0, 1000),
    maplist(same_length(M0), M0),
    maplist(maplist(=(0)), M0),
    phrase(switch(M0, Ms), Ls),
    last(Ms, M),
    maplist(sum_list, M, S0),
    sum_list(S0, S),
    format("Sum: ~d\n", [S]).

answer(1) :-
    phrase_from_file(lines(Ls), 'inputs/input06'),
    bagof([X, Y]-0, (between(0, 999, X), between(0, 999, Y)), M0),
    phrase(fswitch(M0, Ms), Ls),
    last(Ms, M),
    bagof(_, V^member(V-1, M), S0),
    length(S0, S),
    format("Sum: ~d\n", [S]).

answer(2) :-
    format("Nothing\n", []).
