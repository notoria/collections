% Binary Search Tree.

bst_empty(t).

bst_push(V, t, t(t, V, t)).
bst_push(V, t(L0, V0, R0), T) :-
    compare(Rel, V0, V),
    bst_push(Rel, V, t(L0, V0, R0), T), !.

bst_push(<, V, t(L0, V0, t), t(L0, V0, t(t, V, t))).
bst_push(<, V, t(L0, V0, t(L1, V1, R1)), t(L0, V0, T)) :-
    compare(Rel, V1, V),
    bst_push(Rel, V, t(L1, V1, R1), T).
bst_push(=, V0, t(L0, V, R0), t(L0, V, R0)).
bst_push(>, V, t(t, V0, R0), t(t(t, V, t), V0, R0)).
bst_push(>, V, t(t(L1, V1, R1), V0, R0), t(T, V0, R0)) :-
    compare(Rel, V1, V),
    bst_push(Rel, V, t(L1, V1, R1), T).
