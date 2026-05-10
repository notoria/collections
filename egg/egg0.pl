:- library("list").

rule(A+B, C) :-
    ground(A+B),
    integer(A),
    integer(B), !,
    '$integer_add'(A, B, C).
rule(A+(B+C), (A+B)+C).
rule(A+B, B+A).

term(T, T).
term(T0, T) :-
    rule(T0, T).
term(T0, T) :-
    nonvariable(T0),
    term_compound(T0),
    T0 =.. [A|Ts0],
    list_map(term, Ts0, Ts),
    T =.. [A|Ts].

next_term(Ts0, T) :-
    list_element(Ts0, T0),
    term(T0, T),
    \+ list_element(Ts0, T).

egg(T0, Ts) :-
    '@egg'([T0], Ts).

'@egg'(Ts0, Ts) :-
    findall(T, next_term(Ts0, T), Ts1, Ts0),
    Ts1 \= Ts0, !,
    sort(Ts1, Ts2),
    '@egg'(Ts2, Ts).
'@egg'(Ts, Ts).
