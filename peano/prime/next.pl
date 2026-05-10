:- use_module(library(clpz)).

is_prime(P) :-
    P in 2..sup,
    is_prime_(P).

is_prime_(P) :-
    D #> 1,
    D * D #=< P,
    P mod D #= 0,
    label([D]), !,
    false.
is_prime_(_).
