:- include("bdd").
:- library("dcg").
:- library("list").

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

line(Cs) --> map(identity, Cs), "\n", !, { list_map(dif('\n'), Cs) }.

dimacs(E) -->
    map(line, Css0),
    eos,
    % { list_length(Css0, N), portray_clause(user_error, N) },
    {   list_map(dimacs_clause, Css0, [C|Cs]),
        list_foldl(dimacs_conjunction, Cs, C, E)
    }.

dimacs_conjunction(C, S0, (S0/\C)).

dimacs_disjunction(C, S0, (S0\/C)).

ws(E) --> [E], { list_element(" \t", E) }.

dimacs_literal(L) --> '@dimacs_literal'([C|Cs]), { if_(C=(-), (number_chars(V, Cs), L= -V), (number_chars(V, [C|Cs]), L= +V)) }.

'@dimacs_literal'([C|Cs]) -->
    [C], { list_element("-0123456789", C) }, '@dimacs_literal'(Cs).
'@dimacs_literal'([]) --> eos.
'@dimacs_literal'([]), [C] --> [C], { list_map(dif(C), "-0123456789") }, !.

eos([], []).

dimacs_clause(Cs, C) :-
    phrase(dimacs_clause(C), Cs).

dimacs_clause(C) -->
    map('@@dimacs_literal', Ls0),
    {   list_append([L|Ls], [+0], Ls0),
        list_foldl(dimacs_disjunction, Ls, L, C)
    }.

'@@dimacs_literal'(L) --> map(ws, _), dimacs_literal(L).

'@dimacs_clause'([]) --> [].
'@dimacs_clause'([L|Ls]) -->
    map(ws, _), dimacs_literal(L), '@dimacs_clause'(Ls).

:- library("pio").

:- flag(occurs_check, false).

dimacs_test :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "example.cnf"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "sudoku.cnf"), !,
    portray_clause(user_error, parse),
    once(phrase(dimacs(E), Cs0)),
    portray_clause(user_error, bdd),
    % portray_clause(user_error, E),
    bdd(E, D),
    bdd_count(D, C),
    portray_clause(user_output, C),
    false.
