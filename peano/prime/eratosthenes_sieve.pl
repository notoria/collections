:- use_module(library(clpz)).
:- use_module(library(lists)).

primes(Ps) :-
    chain(#<, Ps),
    primes_(Ps).

primes_([]).
primes_([P|Ps]) :-
    maplist(remains(P), Ps),
    primes_(Ps).

remains(P, N) :-
    N mod P #> 0.

/*
primes([], 0).
primes([2], 1).
primes([P0, P1|Ps], N) :-
    N #> 1,
    length([P0, P1|Ps], N),
    [P0, P1|Ps] ins 2..sup,
    chain([P0, P1|Ps], #<),
    % all_distinct([P0, P1|Ps]),
    P0 = 2,
    % P0 #< P1,
    mod(P1, P0) #> 0,
    N1 #= N - 1,
    primes_([P0|Ps], N1),
    primes_([P1|Ps], N1).

primes_([_], 1).
primes_([P0, P1|Ps], N) :-
    % P0 #< P1,
    mod(P1, P0) #> 0,
    N1 #= N - 1,
    primes_([P0|Ps], N1),
    primes_([P1|Ps], N1).

max_([L0], L0).
max_([L0|Ls], M) :-
    M #= max(L0, M1),
    max_(Ls, M1).

memberd(E, [X|Xs]) :-
    if_(E = X, true, memberd(E, Xs)).
%*/

test :-
    length(Ps, 25),
    Ps ins 0..100,
    primes(Ps),
    label(Ps),
    writeq(Ps), nl,
    false.
