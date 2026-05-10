:- use_module(library(clpz)).
:- use_module(library(lists)).

f(T, A, B, C, D, E) :-
    T #= (A*B*E+C*D)/(C*E).

solve(T, Xs, Set) :-
    length(Xs, 5),
    Xs ins Set,
    G =.. [f,T|Xs],
    call(G),
    labeling([], Xs).

:- initialization((solve(5, Xs, 0..9), writeq(Xs), nl)).
