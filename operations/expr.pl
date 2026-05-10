:- library("dcg").
:- library("list").
:- library("fold").
:- library("is").

expr(Es, E) :-
    list_length(Es, S),
    list_equisized(Es, Es0),
    succ(S0, S),
    phrase(expr(E, S0, 0), Es0),
    list_foldl(list_select, Es0, Es, []).

expr(E, S, S) --> [E].
expr(E0+E1, S0, S) -->
    { succ(S1, S0) },
    expr(E0, S1, S2),
    expr(E1, S2, S).
expr(E0-E1, S0, S) -->
    { succ(S1, S0) },
    expr(E0, S1, S2),
    expr(E1, S2, S).
expr(E0*E1, S0, S) -->
    { succ(S1, S0) },
    expr(E0, S1, S2),
    expr(E1, S2, S).
expr(E0/E1, S0, S) -->
    { succ(S1, S0) },
    expr(E0, S1, S2),
    expr(E1, S2, S).
