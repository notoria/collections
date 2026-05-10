vertex(a).
vertex(b).
vertex(c).
vertex(d).

arc_from_to(a, b).
arc_from_to(b, c).
arc_from_to(c, d).
arc_from_to(d, b).

reachable(V, V) :-
    vertex(V).
reachable(From, To) :-
    arc_from_to(From, Next),
    reachable(Next, To).
