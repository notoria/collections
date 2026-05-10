% Binary Search Tree.

bst_empty(t).

bst_push(V, t, t(t, V, t)).
bst_push(V, t(L0, V0, R0), T) :-
    compare(Rel, V0, V),
    bst_push(Rel, V, t(L0, V0, R0), T).

bst_push(<, V, t(L0, V0, R0), t(L0, V0, R)) :-
    bst_push(V, R0, R).
bst_push(=, V, T, T).
bst_push(>, V, t(L0, V0, R0), t(L, V0, R0)) :-
    bst_push(V, L0, L).
