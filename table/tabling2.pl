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

mi(G) :-
    mi_(G, [s([G], G, [])], []).

mi_(_, Gss, Ss) :-
    * false,
    portray_clause(Ss),
    maplist(portray_clause, Gss), nl,
    false.
mi_(G, [s([], G0, _)|_], Ss) :-
    \+ (member(S, Ss), subsumes_term(S, G0)),
    G = G0.
mi_(G, [s([], G0, Ss0)|Gss0], Ss1) :-
    \+ (member(S, Ss1), subsumes_term(S, G0)),
    \+ \+ G = G0,
    !,
    copy_term(G, G1),
    append(Ss0, Ss1, Ss),
    (   bagof(G1, member(G1, Ss), Gs), maplist(dif(G1), Gs) ->
        true
    ;   true
    ),
    append(Gss0, [s([G1], G1, [])], Gss),
    mi_(G, Gss, Ss).
mi_(G, [s([G1|Gs], G0, Hs)|Gss], Ss) :-
    functor(G1, A, N),
    \+ pi(A/N),
    !,
    call(G1),
    mi_(G, [s(Gs, G0, Hs)|Gss], Ss).
mi_(G, [s([G1|Gs], G0, Hs)|Gss], Ss) :-
    (member(H, Hs), subsumes_term(H, G1)),
    member(G1, Ss),
    mi_(G, [s(Gs, G0, Hs)|Gss], Ss).
mi_(G, [s(Gs0, G0, Hs)|Gss0], Ss) :-
    step(Gs0, G0, Hs, Ss, Gss, Gss0),
    mi_(G, Gss, Ss).

step([G1|Gs0], G0, Hs, Ss, Gss, Gss0) :-
    % Assure termination e.g. loop/0.
    \+ (member(H, Hs), subsumes_term(H, G1)),
    % \+ member(G1, Hs),
    % Assure unique solution e.g. `?- fib(1000, F)`.
    (   bagof(G1, member(G1, Ss), Gs1), maplist(dif(G1), Gs1) ->
        true
    ;   true
    ),
    !,
    findall(s(Gs, G0, [G1|Hs]), head_body(G1, Gs, Gs0), Gss, Gss0).
step(_, _, _, _, Gss, Gss).

pi(fib/2).
pi(loop/0).
pi(loop/1).
pi(p/2).
pi(nat/2).

head_body(fib(0, 0), Rs, Rs).
head_body(fib(1, 1), Rs, Rs).
head_body(fib(N, F), [
    N > 1,
    succ(N1, N),
    succ(N2, N1),
    fib(N1, F1),
    fib(N2, F2),
    F is F1 + F2
|Rs], Rs).
head_body(loop, [
    loop
|Rs], Rs).
head_body(loop(a), [
    loop(a)
|Rs], Rs).
head_body(loop(b), Rs, Rs).
head_body(p(A, B), [
    member(A, "abc"),
    member(B, [0,1,2])
|Rs], Rs).
head_body(nat(N0, N), [
    nat(N0, N1),
    succ(N1, N)
|Rs], Rs).
head_body(nat(N, N), Rs, Rs).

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
