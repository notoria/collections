#!/usr/bin/swipl -f

:- set_prolog_flag(verbose, silent).

%:- initialization main.

equal(M, N, true) :- M #= N.
equal(M, N, false) :- M #\= N.

% is_prime(2).
is_prime(N) :-
    if_(equal(N, 2),
        true,
        (
            N in 3..sup,
            if_(equal(mod(N, 2), 0), false, is_prime_(3, N))
        )
    ).

is_prime_(N0, P) :-
    N0 #< P,
    N #= N0 + 2,
    if_(equal(mod(P, N0), 0), false, is_prime_(N, P)).
is_prime_(N, P) :- N #>= P.

my_prime(2, true).
my_prime(P, true) :-
    P in 2..sup,
    % F0 in 1..sup,
    % F1 in 2..sup,
    % F0 #< F1,
    % F1 #=< P,
    % P #= F0 * F1,
    % F0 #= 1,
    \+ not_prime(P, true).

% Best result, is it?
not_prime(N, true) :- N in inf..1.
not_prime(N, true) :-
    N in 2..sup,
    F0 in 2..sup,
    F1 in 2..sup,
    N #= F0 * F1,
    !. % Why?
not_prime(N, false) :- \+ not_prime(N, true).

% What is the alternative?
