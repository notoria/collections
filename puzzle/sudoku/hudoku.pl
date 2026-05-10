pairs_keys_values([], [], []).
pairs_keys_values([K-V|KVs], [K|Ks], [V|Vs]) :-
    pairs_keys_values(KVs, Ks, Vs).

group_pairs_by_key([], []).
group_pairs_by_key([K-V|KVs0], [K-[V|Vs]|KVs]) :-
    same_key(K, KVs0, Vs, KVs1),
    group_pairs_by_key(KVs1, KVs).

same_key(K, [K0-V|KVs0], [V|Vs], KVs) :-
    K == K0, !,
    same_key(K, KVs0, Vs, KVs).
same_key(_, KVs, [], KVs).

:- include("sudoku").
