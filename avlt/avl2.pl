% Source: https://www.cs.cmu.edu/~15122/slides/review/16-avl.pdf
% AVL Tree.

avl_empty(t).

avl_height(t, 0).
avl_height(t(L, _, R), H) :-
    avl_height(L, Lh),
    avl_height(R, Rh),
    '$compare'(_, Lh, Rh, _, H0),
    '$number_add'(1, H0, H).

avl_push(V, T0, T) :-
    avl_push_(V, T0, T).

avl_push_(V, t, t(t, V, t)).
avl_push_(V, t(L0, V0, R0), T) :-
    % '$arg'(unify, 1, T0, V0),
    compare(O, V0, V),
    avl_push_(O, V, t(L0, V0, R0), T).

avl_push_(<, V, t(L, V0, R0), T) :-
    avl_push_(V, R0, R),
    avl_height(L, Lh),
    avl_height(R, Rh),
    '$number_sub'(Rh, Lh, D),
    avl_balance_right(D, t(L, V0, R), T).
avl_push_(=, V, T, T).
avl_push_(>, V, t(L0, V0, R), T) :-
    avl_push_(V, L0, L),
    avl_height(L, Lh),
    avl_height(R, Rh),
    '$number_sub'(Rh, Lh, D),
    avl_balance_left(D, t(L, V0, R), T).

avl_balance_left(2, t(L0, V0, R0), T) :-
    avl_height(L0, Lh),
    avl_height(R0, Rh),
    '$compare'(>, Lh, Rh, _, _), !,
    avl_rotate_right(t(L0, V0, R0), T).
avl_balance_left(2, t(L0, V0, R0), T) :-
    avl_rotate_left(L0, L1),
    avl_rotate_right(t(L1, V0, R0), T).
avl_balance_left(D, T, T) :-
    D @< 2.

avl_balance_right(2, t(L0, V0, R0), T) :-
    avl_height(L0, Lh),
    avl_height(R0, Rh),
    '$compare'(<, Lh, Rh, _, _), !,
    avl_rotate_left(t(L0, V0, R0), T).
avl_balance_right(2, t(L0, V0, R0), T) :-
    avl_rotate_right(R0, R1),
    avl_rotate_left(t(L0, V0, R1), T).
avl_balance_right(D, T, T) :-
    D @< 2.

avl_rotate_left(t(L0, V0, t(L1, V1, R1)), t(t(L0, V0, L1), V1, R1)).
avl_rotate_right(t(t(L0, V0, R0), V1, R1), t(L0, V0, t(R0, V1, R1))).
