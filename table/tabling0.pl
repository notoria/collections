:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(error)).
:- use_module(library(format)).
:- use_module(library(lists)).

succ(X, S) :-
    can_be(integer,X),
    can_be(integer,S),
    ( nonvar(X) -> S is X+1 ; X is S-1, X >= 0 ).

fib(0, 0).
fib(1, 1).
fib(N, F) :-
    N > 1,
    succ(N0, N),
    succ(N1, N0),
    fib(N0, F0),
    fib(N1, F1),
    F is F0 + F1.

:- dynamic(solution_fib_/1).

mi_fib(G) :-
    mi_fib_([G], []).

new_solution_fib(G) :-
    \+ solution_fib_(G),
    assertz(solution_fib_(G)).

mi_fib_(Gs, Hs) :-
    false,
    portray_clause([Gs,Hs]),
    false.
mi_fib_([], _).
mi_fib_([], Hs) :-
    false,
    \+ (member(H, Hs), \+ solution_fib_(H), assertz(solution_fib_(H)), false).
mi_fib_([G|Gs], Hs) :-
    \+ subsumes_term(fib(_, _), G),
    call(G),
    mi_fib_(Gs, Hs).
mi_fib_([G0|Gs0], Hs) :-
    solution_fib_(G0), !,
    mi_fib_(Gs0, Hs).
mi_fib_([G0|Gs0], Hs) :-
    member(G0, Hs),
    new_solution_fib(G0),
    mi_fib_(Gs0, Hs).
mi_fib_([G0|Gs0], Hs) :-
    % maplist(dif(G0), Hs),
    \+ member(G0, Hs),
    head_body(G0, Gs, Gs0),
    mi_fib_(Gs, [G0|Hs]).

head_body(fib(0, 0), Rs, Rs).
head_body(fib(1, 1), Rs, Rs).
head_body(fib(N, F), [
    N > 1,
    succ(N0, N),
    succ(N1, N0),
    fib(N0, F0),
    fib(N1, F1),
    F is F0 + F1
|Rs], Rs).
