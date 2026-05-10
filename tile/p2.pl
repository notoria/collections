:- library("list").

tile0(a, "uba").
tile0(b, "vab").
tile0(u, "bu").
tile0(v, "va").
tile0([T0|Ts0], Ts) :-
    list_map(tile0, [T0|Ts0], Ts).

phi(F) :-
    '$float_sqr'(F0, 5.0),
    '$float_add'(1.0, F0, F1),
    '$float_mul'(2.0, F, F1).

rotate(T, Ps0, Ps) :-
    false.
translate(V, Ps0, Ps) :-
    false.

tile1(a(_), []).

test :-
    list_length(T, 7),
    T = [u|_],
    list_chain(tile, T),
    list_last(T, Tiles),
    portray_clause(user_output, Tiles),
    false.
