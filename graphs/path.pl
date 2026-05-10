:- library("dcg").

edge(VVss, V0, V) :-
    list_element(VVss, V0-Vs0),
    list_element(Vs0, V).

path(R_2, V0, V) --> path([V0], R_2, V0, V).

path(Vs, R_2, V, V) --> [].
path(Vs, R_2, V0, V) -->
    [V0],
    { call(R_2, V0, V1), list_map(dif(V1), Vs) },
    path([V1|Vs], R_2, V1, V).
