:- library("list").

drill(T0, T) :-
    nonvariable(T0),
    T0 =.. [F|Ts0],
    list_map(drill, Ts0, Ts),
    T =.. [F|Ts].
drill(_, _).
