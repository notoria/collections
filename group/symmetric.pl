% :- library("dcg").
:- library("list").

symmetric(N, Es) :-
    list_length(E0, N),
    E0 = [0|_],
    list_chain(succ, E0),
    list_equisized(E0, E),
    '@findall'(E, list_foldl(list_select, E0, E, []), Es).

compose(E0, E1, E) :-
    list_map('@compose'(E0), E1, E).

'@compose'(Es, E0, E) :-
    list_nth0(E0, Es, E).

inverse(E0, E) :-
    list_equisized(E0, E),
    '@inverse'(E, E0, 0).

'@inverse'(_, [], _).
'@inverse'(E, [X|E0], I0) :-
    list_nth0(X, E, I0),
    succ(I0, I),
    '@inverse'(E, E0, I).

test :-
    symmetric(10, Es),
    '$gc',
    _ = Es,
    false.
