% Source: https://www.cs.cmu.edu/~15122/slides/review/16-avl.pdf
% AVL Tree.

avl_empty(t(0)).

avl_height(t(0), t(0)).
avl_height(t(_, V, L0, R0), t(H, V, L, R)) :-
    avl_height(L0, L),
    avl_height(R0, R),
    '$arg'(unify, 0, L, Hl),
    '$arg'(unify, 0, R, Hr),
    '$compare'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H).

avl_push(V, T0, T) :-
    avl_push_(V, T0, T).

avl_push_(V, t(0), t(1, V, t(0), t(0))).
avl_push_(V, t(H0, V0, L0, R0), T) :-
    % '$arg'(unify, 1, T0, V0),
    compare(Rel, V0, V),
    avl_push_(Rel, V, t(H0, V0, L0, R0), T).

avl_push_(<, V, t(_, V0, L, R0), T) :-
    avl_push_(V, R0, R),
    '$arg'(unify, 0, L, Hl),
    '$arg'(unify, 0, R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$compare'(_, Hl, Hr, _, H1),
    '$number_add'(1, H1, H),
    avl_balance_right(D, t(H, V0, L, R), T).
avl_push_(=, V, T, T).
avl_push_(>, V, t(_, V0, L0, R), T) :-
    avl_push_(V, L0, L),
    '$arg'(unify, 0, L, Hl),
    '$arg'(unify, 0, R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$compare'(_, Hl, Hr, _, H1),
    '$number_add'(1, H1, H),
    avl_balance_left(D, t(H, V0, L, R), T).

avl_balance_left(2, t(_, V, L, R), T) :-
    '$arg'(unify, 0, L, Hl),
    '$arg'(unify, 0, R, Hr),
    '$compare'(>, Hl, Hr, _, _), !,
    avl_rotate_right(t(0, V, L, R), T).
avl_balance_left(2, t(_, V, L0, R), T) :-
    avl_rotate_left(L0, L),
    avl_rotate_right(t(0, V, L, R), T).
avl_balance_left(D, T, T) :-
    D @< 2.

avl_balance_right(2, t(H, V, L, R), T) :-
    '$arg'(unify, 0, L, Hl),
    '$arg'(unify, 0, R, Hr),
    '$compare'(<, Hl, Hr, _, _), !,
    avl_rotate_left(t(H, V, L, R), T).
avl_balance_right(2, t(_, V, L, R0), T) :-
    avl_rotate_right(R0, R),
    avl_rotate_left(t(_, V, L, R), T).
avl_balance_right(D, T, T) :-
    D @< 2.

avl_rotate_left(
    t(_, V0, L0, t(_, V1, L1, R1)), t(H0, V1, t(H1, V0, L0, L1), R1)
) :-
    '$arg'(unify, 0, L0, Hl0),
    '$arg'(unify, 0, L1, Hl1),
    '$compare'(_, Hl0, Hl1, _, H2),
    '$number_add'(1, H2, H1),
    '$arg'(unify, 0, R1, Hr1),
    '$compare'(_, H1, Hr1, _, H3),
    '$number_add'(1, H3, H0).

avl_rotate_right(
    t(_, V1, t(_, V0, L0, R0), R1), t(H0, V0, L0, t(H1, V1, R0, R1))
) :-
    '$arg'(unify, 0, R0, Hr0),
    '$arg'(unify, 0, R1, Hr1),
    '$compare'(_, Hr0, Hr1, _, H2),
    '$number_add'(1, H2, H1),
    '$arg'(unify, 0, L0, Hl1),
    '$compare'(_, H1, Hl1, _, H3),
    '$number_add'(1, H3, H0).
