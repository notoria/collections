nat(0).
nat(s(X)) :-
    nat(X).

less(0, s(_)).
less(s(X), s(Y)) :-
    less(X, Y).

add(0, Y, Y).
add(s(X), Y, s(Z)) :-
    add(X, Y, Z).

fib0(0, 0).
fib0(s(X), Y) :-
    fib0_(X, Y).

fib0_(0, s(0)).
fib0_(s(X), Y) :-
    false.

fib(N, F) :-
    fib(N, s(F), 0, s(0), F).

fib(0, _, F, _, F).
fib(s(N), s(E), F0, F1, F) :-
    add(F0, F1, F2),
    fib(N, E, F1, F2, F).
