:- library("list").

p(true).
n(false).

problem(K, _V, Ns, [(p(Vs):-G)|Cs]) :-
    findall(
        H-Cs,
        (call_nth(list_element(Ns, N), M), clause(M, K, N, H, Cs)),
        HCss
    ),
    list_map(term_arg0(0), HCss, [G0|Gs]),
    list_map(term_arg0(1), HCss, Css),
    list_append(Css, Cs),
    list_foldl(assemble, Gs, G0, G),
    '$unique_variables'(G, Vs).
    % term_variables(G, Vs0),
    % alleq(Vs0),
    % term_variables(G, Vs),
    % length(Vs, V).

assemble(G0, G, (G,G0)).

clause(M, K, N, H, Cs) :-
    disjunction(K, N, Vs-Gs),
    number_chars(M, Ns1),
    atom_chars(A, [d|Ns1]),
    H =.. [A|Vs],
    findall((H:-G), list_element(Gs, G), Cs).

disjunction(K, N, Vs-Gs) :-
    '$integer'(K),
    '$integer'(N),
    '$integer_exp'(2, K, Max),
    N @>= 0,
    N @< Max, !,
    list_length(Vs, K),
    disjunction_(Vs, N, Gs).
disjunction(K, N, _) :-
    throw(error(unknown(K,N),disjunction/3)).

disjunction_([], 0, []).
disjunction_([V|Vs], N, [G|Gs]) :-
    choice(V, N, G),
    '$integer_shr'(N, 1, N0),
    disjunction_(Vs, N0, Gs).

choice(V, N, p(V)) :-
    '$integer_and'(N, 1, 1), !.
choice(V, N, n(V)) :-
    '$integer_and'(N, 1, 0), !.

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    list_map(=(A), Cs),
    bindings(Bs).

alleq([]).
alleq([A|As]) :-
    split_eq(A, As, Cs),
    % split(As, Bs, Cs),
    % list_map(=(A), Bs),
    alleq(Cs).

split([], [], []).
split([A|As], [A|Bs], Cs) :-
    split(As, Bs, Cs).
split([A|As], Bs, [A|Cs]) :-
    split(As, Bs, Cs).

split_eq(_, [], []).
split_eq(Z, [Z|As], Bs) :-
    split_eq(Z, As, Bs).
split_eq(Z, [A|As], [A|Bs]) :-
    split_eq(Z, As, Bs).
