:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

position(_, []) --> [].
position(P0, [P0|Ps]) --> "^",
    { [X0, Y0] = P0, Y1 is Y0 + 1, P1 = [X0, Y1] },
    position(P1, Ps).
position(P0, [P0|Ps]) --> "<",
    { [X0, Y0] = P0, X1 is X0 - 1, P1 = [X1, Y0] },
    position(P1, Ps).
position(P0, [P0|Ps]) --> "v",
    { [X0, Y0] = P0, Y1 is Y0 - 1, P1 = [X0, Y1] },
    position(P1, Ps).
position(P0, [P0|Ps]) --> ">",
    { [X0, Y0] = P0, X1 is X0 + 1, P1 = [X1, Y0] },
    position(P1, Ps).

position2(_, _, []) --> [].
position2(P0, P1, [P0|Ps]) --> "^",
    { [X0, Y0] = P0, Y1 is Y0 + 1, P = [X0, Y1] },
    position2(P1, P, Ps).
position2(P0, P1, [P0|Ps]) --> "<",
    { [X0, Y0] = P0, X1 is X0 - 1, P = [X1, Y0] },
    position2(P1, P, Ps).
position2(P0, P1, [P0|Ps]) --> "v",
    { [X0, Y0] = P0, Y1 is Y0 - 1, P = [X0, Y1] },
    position2(P1, P, Ps).
position2(P0, P1, [P0|Ps]) --> ">",
    { [X0, Y0] = P0, X1 is X0 + 1, P = [X1, Y0] },
    position2(P1, P, Ps).

answer(1) :-
    phrase_from_file(position([0, 0], Ps), 'inputs/input03'),
    setof(X, X^member(X, Ps), Xs),
    length(Xs, C),
    format("Count: ~d\n", [C]).

answer(2) :-
    phrase_from_file(position2([0, 0], [0, 0], Ps), 'inputs/input03'),
    setof(X, X^member(X, Ps), Xs),
    length(Xs, C),
    format("Count: ~d\n", [C]).
