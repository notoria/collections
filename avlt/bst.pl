% Binary Search Tree.

bst_empty(t).

% bst_insert(K-V, T0, T) :-
%     bst_insert(K, V, T0, T).

bst_insert(K, V, t, t(K,V,t,t)).
bst_insert(K, V, t(K0,V0,L0,R0), T) :-
    '$term_compare'(Rel, K0, K, _, _),
    bst_insert(Rel, K, V, t(K0,V0,L0,R0), T).

bst_insert(<, K, V, t(K0,V0,L0,R0), t(K0,V0,L0,R)) :-
    bst_insert(K, V, R0, R).
bst_insert(=, K, V, t(K,_,L,R), t(K,V,L,R)).
bst_insert(>, K, V, t(K0,V0,L0,R0), t(K0,V0,L,R0)) :-
    bst_insert(K, V, L0, L).

bst_remove(K, V, t(K0,V0,L0,R0), T) :-
    '$term_compare'(Rel, K0, K, _, _),
    '@bst_remove'(Rel, K, V, t(K0,V0,L0,R0), T).

'@bst_remove'(<, K, V, t(K0,V0,L0,R0), t(K0,V0,L0,R)) :-
    bst_remove(K, V, R0, R).
'@bst_remove'(=, K, V, t(K,V,L,R), T) :-
    once(bst_merge(L, R, T)). % Arbitrary.
    % once(bst_merge(R, L, T)). % Arbitrary.
'@bst_remove'(>, K, V, t(K0,V0,L0,R0), t(K0,V0,L,R0)) :-
    bst_remove(K, V, L0, L).

bst_merge(t, T, T).
bst_merge(T, t, T).
bst_merge(t(K0,V0,L0,R0), R1, t(K0,V0,L0,R)) :-
    bst_merge(R0, R1, R).
bst_merge(L0, t(K1,V1,L1,R1), t(K1,V1,L,R1)) :-
    bst_merge(L0, L1, L).


bst_push(V, T0, T) :-
    bst_insert(V, V, T0, T).

bst_test([T0,T1,T2,T3,T4,T5,T6]) :-
    bst_empty(T0),
    bst_insert(1, 1, T0, T1),
    bst_insert(0, 0, T1, T2),
    bst_insert(2, 2, T2, T3),
    bst_remove(0, 0, T3, T4),
    bst_remove(1, 1, T3, T5),
    bst_remove(2, 2, T3, T6).
