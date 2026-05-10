variables(Ts0, T) -->
    { variable(T) }, !,
    [T].
variables(Ts0, T) -->
    { atomic(T) }, !.
variables(Ts0, T) -->
    { compound(T), list_element(Ts0, T0), T0 == T }, !.
variables(Ts0, T) -->
    { compound(T) }, !,
    { T =.. [N|Ts] },
    map(variables([T|Ts0]), Ts).
