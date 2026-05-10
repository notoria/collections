:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(error)).
:- use_module(library(format)).
:- use_module(library(lists)).

succ(X, S) :-
    can_be(integer,X),
    can_be(integer,S),
    ( nonvar(X) -> S is X+1 ; X is S-1, X >= 0 ).

/*
mi(G) :-
    mi_([[G]-G], G).

mi_([[]-Vs], Vs).
mi_([[Gs0-Vs0|Gss0], Vs) :-
    step(Gs0, Vs0, Gss, Gss0),
    mi_(Gss, Vs).

step([], _, Gss, Gss).
step([G|Gs0], _, Gss, Gss0) :-
    findall(Gs-Vs0, head_body(G0, Gs, Gs0), Gss, Gss0).
%*/

:- dynamic(s/1). % No error if missing.

solution(H) :-
    \+ s(H), !,
    assertz(s(H)).
solution(_).


mi(G) :-
    mi_([s([G], G, [], new)], G, []).

mi_(Gss, _, _) :-
    * false,
    maplist(portray_clause, Gss), nl,
    false.
mi_([s([], G0, Hs, _)|_], G0, _) :-
    * maplist(solution, Hs).
mi_([s([], G, Hs, _)|Gss], G0, Ss) :-
    copy_term(G0, G), !,
    * maplist(solution, Hs).
mi_([s([G|Gs], Vs0, Hs, Mode)|Gss], Vs) :-
    functor(G, A, N),
    \+ pi(A/N),
    !,
    call(G),
    mi_([s(Gs, Vs0, Hs, Mode)|Gss], Vs).
mi_([s([G|Gs], Vs0, Hs, _)|Gss], Vs) :-
    s(G),
    mi_([s(Gs, Vs0, Hs, old)|Gss], Vs).
mi_([s(Gs0, Vs0, Hs, Mode)|Gss0], Vs) :-
    step(Gs0, Vs0, Hs, Mode, Gss, Gss0),
    mi_(Gss, Vs).

step([G0|Gs0], Vs, Hs, Mode, Gss, Gss0) :-
    \+ member(G0, Hs), % Assure termination e.g. loop0/0.
    findall(G0, s(G0), Gs1), maplist(dif(G0), Gs1),
    % \+ s(G0), % Assure unique solution e.g. `?- fib(1000, F)`.
    !,
    findall(s(Gs, Vs, [G0|Hs], Mode), head_body(G0, Gs, Gs0), Gss, Gss0).
step(_, _, _, Gss, Gss).

pi(fib/2).
pi(loop0/0).
pi(loop/1).
pi(p/2).

head_body(fib(0, 0), [solution(fib(0, 0))|Rs], Rs).
head_body(fib(1, 1), [solution(fib(1, 1))|Rs], Rs).
head_body(fib(N, F), [
    N > 1,
    succ(N1, N),
    succ(N2, N1),
    fib(N1, F1),
    fib(N2, F2),
    F is F1 + F2,
    solution(fib(N, F))
|Rs], Rs).
head_body(loop0, [
    loop0,
    solution(loop0)
|Rs], Rs).
head_body(loop(a), [
    loop(a),
    solution(loop(a))
|Rs], Rs).
head_body(loop(b), [solution(loop(b))|Rs], Rs).
head_body(p(A, B), [
    member(A, "abc"),
    member(B, [0,1,2]),
    solution(p(A, B))
|Rs], Rs).

:- use_module(library(tabling)).

:- table p/3.
p(A, B, C) :-
    (var(C) -> nonvar(A) ; true),
    member(A, "abc"),
    member(B, [0,1,2]).

:- table fib/2.
fib(0, 0).
fib(1, 1).
fib(N, F) :-
    N > 1,
    succ(N1, N),
    succ(N2, N1),
    fib(N1, F1),
    fib(N2, F2),
    F is F1 + F2.
