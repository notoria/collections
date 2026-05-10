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
reachable(V0, V) :-
    arc_from_to(V0, V1),
    reachable(V1, V).
    % reachable(V0, V1),
    % arc_from_to(V1, V).
