mi(G) :-
    mi(G, true).

mi(G, Cont) :-
    G \= (_, _), !,
    step_goal(G),
    step(Cont).
mi((A, B), Cont) :-
    mi(A, (B, Cont)).

step(true).
step((A, B)) :-
    mi(A, B).

step_goal(G) :-
    G \= true, !,
    head_body(G, B),
    mi(B, true).
step_goal(true).

head_body(element([A|_], A), true).
head_body(element([_|As], A), element(As, A)).
