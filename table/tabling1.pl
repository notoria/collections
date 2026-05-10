:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(error)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(time)).

succ(X, S) :-
    can_be(integer,X),
    can_be(integer,S),
    ( nonvar(X) -> S is X+1 ; X is S-1, X >= 0 ).

/*
mi(G) :-
    mi_([G], []).

mi_([], _).
mi_([G0|Gs0], Hs) :-
    \+ member(G0, Hs),
    head_body(G0, Gs, Gs0),
    mi_(Gs, [G0|Hs]).
%*/

:- dynamic(s/1). % No error if missing.

solution(H) :-
    ground(H), \+ s(H),
    % \+ (s(H0), dif(H, H0)), % Remove solution?
    !,
    assertz(s(H)).
solution(_).

mi(G) :-
    mi_([G], [], new).

mi_([], _, _).
mi_([G|Gs], Hs, Mode) :-
    * false,
    portray_clause([[G|Gs],Hs,Mode]),
    false.
mi_([G|Gs], Hs, Mode) :-
    functor(G, A, N),
    \+ pi(A/N),
    !,
    call(G),
    mi_(Gs, Hs, Mode).
mi_([G|Gs], Hs, _) :-
    false,
    % This order because of new solutions.
    \+ \+ member(G, Hs),
    s(G),
    mi_(Gs, Hs, old).
mi_([G0|Gs0], Hs, Mode) :-
    * Mode = new,
    % Slow first solution then very slow.
    % maplist(dif(G0), Hs),
    % \+ member(G0, Hs), % Assure termination e.g. loop/0.
    % \+ (member(H, Hs), G0 = H),
    \+ (member(H, Hs), subsumes_term(G0, H)),
    % Fast first solution then very slow.
    % findall(G0, s(G0), Gs1), maplist(dif(G0), Gs1),
    % \+ s(G0), % Assure unique solution e.g. `?- fib(1000, F)`.
    head_body(G0, Gs, Gs0),
    mi_(Gs, [G0|Hs], new). % TOTRY: Retry a solution then continue computation.
mi_([G|Gs], Hs, Mode) :-
    false,
    member(H, Hs),
    subsumes_term(G, H),
    mi_(Gs, Hs, Mode).

pi(fib/2).
pi(loop/0).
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
head_body(loop, [
    loop,
    solution(loop)
|Rs], Rs).
head_body(loop(a), [
    loop(a),
    solution(loop(a))
|Rs], Rs).
head_body(loop(b), [solution(loop(b))|Rs], Rs).
head_body(p(A, B), [
    p(A, B),
    member(A, "abc"),
    member(B, [0,1,2]),
    solution(p(A, B))
|Rs], Rs).
head_body(p(A, B), [solution(p(A, B))|Rs], Rs).


:- use_module(library(tabling)).

% Loops.
:- table nat/2.
nat(N0, N) :-
    nat(N0, N1),
    succ(N1, N).
nat(N, N).

:- table p/2.
p(A, B) :-
    p(A, B),
    member(A, "abc"),
    member(B, [0,1,2]).
p(_, _).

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
