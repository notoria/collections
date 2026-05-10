:- library("list").

pair_key_value(K-V, K, V).

pairs(L, Ms, Ns) :-
    list_length(As, L),
    pairs_(As, [], Ms, Ns).

pairs_([], Bs, [[]], [Bs]).
pairs_([A|As], Bs, [[A|As]|Ms], [Bs|Ns]) :-
    pairs_(As, [_|Bs], Ms, Ns).

lists([], []).
lists([L|Ls], [[L|Ls]|Lss]) :-
    lists(Ls, Lss).
