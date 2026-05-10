:- library("is").
:- library("list").
:- library("format").

solve :-
    between(1, 142857, S),
    N0 is 2*S,
    N1 is 3*S,
    N2 is 4*S,
    N3 is 5*S,
    N4 is 6*S,
    number_chars(N0, Cs0),
    number_chars(N1, Cs1),
    number_chars(N2, Cs2),
    number_chars(N3, Cs3),
    number_chars(N4, Cs4),
    list_map(list_equisized(Cs0), [Cs1,Cs2,Cs3,Cs4]),
    '$sort'(@=<, Cs0, Ds),
    '$sort'(@=<, Cs1, Ds),
    '$sort'(@=<, Cs2, Ds),
    '$sort'(@=<, Cs3, Ds),
    '$sort'(@=<, Cs4, Ds),
    portray_clause(user_output, S).
