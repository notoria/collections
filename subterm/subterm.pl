:- library("list").

/*
subterm(T0, T) :-
    nonvar(T0), !,
    subterm_(T0, T).
subterm(T, T).

subterm_(T, T) :-
    atomic(T), !.
subterm_(T, T).
subterm_(T0, T) :-
    T0 =.. [_|Ts],
    element(Ts, T1),
    subterm(T1, T).
% */

% Post-order walk.
subterm(T0, T) :-
    nonvariable(T0),
    compound(T0),
    T0 =.. [_|Ts],
    list_element(Ts, T1),
    subterm(T1, T).
subterm(T, T).
