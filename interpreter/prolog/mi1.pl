mi(G) :-
    G \= true,
    G \= (_, _), !,
    head_body(G, Body),
    mi(Body).
mi(true).
mi((A, B)) :-
    mi(A),
    mi(B).

mi1(_, 0) :-
    throw(error(failure_error, mi1/2)).
mi1(G, N) :-
    G \= true,
    G \= (_, _), !,
    N0 is N - 1,
    head_body(G, Body),
    mi1(Body, N0).
mi1(true, _).
mi1((A, B), N) :-
    N0 is N - 1,
    catch(mi1(A, N0), error(failure_error, PI), true),
    mi1_(PI, A, B, N0).

mi1_(PI, _, B, N0) :-
    var(PI), !,
    mi1(B, N0).
mi1_(PI, A, B, N0) :-
    mi1(B, N0),
    mi1(A, N0).

head_body(a(2), true) :- write('a\n').
head_body(r(1), r(1)).
head_body(r(0), true).
