#!/usr/bin/swipl -f

:- set_prolog_flag(verbose, silent).

%:- initialization main.

is_partition(Ls, N) :-
    N #> 0,
    Ls ins 1..sup,
    is_increasing_order(Ls),
    sum(Ls, #=, N),
    true.

is_increasing_order([]).
is_increasing_order([A0]) :- A0 in inf..sup.
is_increasing_order([A0, A1|As]) :-
    A0 in inf..sup,
    A1 in inf..sup,
    A0 #=< A1,
    if_(As = [], true, is_increasing_order([A1|As])).

goal :-
    N #= 7,
    M in 0..N,
    labeling([], [M]),
    length(Ls, M),
    is_partition(Ls, N),
    labeling([], Ls),
    portray_clause(Ls).
