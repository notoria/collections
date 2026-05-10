#!/usr/bin/swipl -f

:- set_prolog_flag(verbose, silent).

%:- initialization main.

% Not correct.
fac(N, F) :-
    if_(N #> 0,
        (
        N1 #= N - 1,
        fac(N1, F1),
        F #= N * F1
        ),
        (F #= 1, N #< 1)).
