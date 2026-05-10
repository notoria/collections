% :- library("dcg").
:- library("list").
:- library("format").

transform(compaction, S0, S) :-
    list_select(V0=V1, S0, S1),
    % variable(V0),
    V0 == V1, !,
    S = S1.
transform(anteposition, S0, S) :-
    list_select(T=V, S0, S1),
    variable(V),
    nonvariable(T), !,
    S = [V=T|S1].
transform(splitting, S0, S) :-
    list_select(T0=T1, S0, S1),
    nonvariable(T0),
    nonvariable(T1),
    term_functor(T0, F),
    term_functor(T1, F),
    T0 =.. [N|Ts0],
    T1 =.. [N|Ts1],
    list_equisized(Ts0, Ts),
    list_map(equation, Ts, Ts0, Ts1),
    list_append(Ts, S1, S).
transform(confrontation, S0, S) :-
    list_foldl(list_select, [V0=T0,V1=T1], S0, S1),
    variable(V0),
    nonvariable(T0),
    nonvariable(T1),
    V0 == V1,
    size(T0, N0),
    size(T1, N1),
    \+ N0 @> N1, !,
    S = [V0=T0,T0=T1|S1].
transform(elimination, S0, S) :-
    list_select(V=W, S0, S1),
    variable(V),
    variable(W),
    '$unique_variables'(V+S1, [V|Vs]),
    \+ '$unique_variables'(S1, Vs), !,
    % '$unique_variables'(S1, Vs1),
    % list_equisized(Vs1, [V|Vs]),
    % '$unique_variables'(V+Vs1, [V|Vs]),
    copy([V|Vs]+S1, [W|Vs]+S2),
    S = [V=W|S2].

equation(T0=T1, T0, T1).

size(T, S) :-
    '@size'(T, 0, S).

'@size'(T, S0, S) :-
    variable(T), !,
    S = S0.
'@size'(T, S0, S) :-
    succ(S0, S1),
    T =.. [_|Ts],
    list_foldl('@size', Ts, S1, S).
