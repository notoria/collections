:- library("list").
:- include("bagof").
:- flag(occurs_check, false).

permutation(Es0, Es) :-
    list_equisized(Es0, Es),
    list_foldl(list_select, Es, Es0, []).

test(N, CntS) :-
    list_length(L, N),
    wall_time(inferences(countall(setof(t, permutation(L,L), [t]), CntS))).
    % countall(setof(t, permutation(L,L), [t]), CntS).

member(E, Es) :-
    list_element(Es, E).
