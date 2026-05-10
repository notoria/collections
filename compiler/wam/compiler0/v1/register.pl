register_map(G_2, put(variable(V0),A0), put(variable(V),A)) :-
    call(G_2, V0, V),
    call(G_2, A0, A).
register_map(G_2, put(value(V0),A0), put(value(V),A)) :-
    call(G_2, V0, V),
    call(G_2, A0, A).
register_map(G_2, put(constant(C),A0), put(constant(C),A)) :-
    call(G_2, A0, A).

register_map(G_2, get(variable(V0),A0), get(variable(V),A)) :-
    call(G_2, V0, V),
    call(G_2, A0, A).
register_map(G_2, get(value(V0),A0), get(value(V),A)) :-
    call(G_2, V0, V),
    call(G_2, A0, A).
register_map(G_2, get(constant(C),A0), get(constant(C),A)) :-
    call(G_2, A0, A).
