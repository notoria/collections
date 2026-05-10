:- library("list").
:- library("format").

term(Fs, S, T) :-
    term(Fs, T, S, 0),
    '$unique_variables'(T, Vs),
    bindings(Vs).

term(_Fs, _T, S, S).
term(Fs, T, S0, S) :-
    succ(S1, S0),
    '$unique_variables'(T, Vs),
    list_element(Vs, V),
    list_element(Fs, F),
    term_functor(V, F),
    term(Fs, T, S1, S).

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    list_map(=(A), Cs),
    bindings(Bs).

test :-
    Gs = [nat(_),nat(_)],
    term([z/0,s/1], 1, Gs),
    portray_clause(user_output, Gs),
    false.
