:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

lines([]) --> [].
lines([Ls|Lss]) --> seq(Ls), "\n", lines(Lss).

triple([]) --> [].
triple([A, B, C]) --> seq(A), "x", seq(B), "x", seq(C).

triple_a(A, B) :-
    phrase(triple(Ts), B),
    maplist(number_chars, [T0, T1, T2], Ts),
    A is 2 * (T0 + T1 + T2) + min(T0, min(T1, T2)).

triple_b(A, B) :-
    phrase(triple(Ts), B),
    maplist(number_chars, [T0, T1, T2], Ts),
    M is max(T0, max(T1, T2)),
    select(M, [T0, T1, T2], [S0, S1]), !,
    A is 2 * (S0 + S1) * T0 * T1 * T2.

answer(1) :-
    phrase_from_file(lines(Ls), 'inputs/input02'),
    maplist(triple_a, Ts, Ls),
    sum_list(Ts, S),
    format("Sum: ~d\n", [S]).
answer(2) :-
    phrase_from_file(lines(Ls), 'inputs/input02'),
    maplist(triple_b, Ts, Ls),
    sum_list(Ts, S),
    format("Sum: ~d\n", [S]).
