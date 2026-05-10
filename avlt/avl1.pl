avl_empty(avl(-1)).

avl_push(V, T0, T) :-
    avl_push_(V, T0, T), !.

avl_push_(V, avl(-1), avl(0, V, avl(-1), avl(-1))).
avl_push_(V, avl(B0, V0, L0, R0), T) :-
    compare(O, V0, V),
    avl_push_(O, V, avl(B0, V0, L0, R0), T1),
    avl_balance(T1, T).

avl_push_(<, V, avl(_, V0, L0, R0), avl(B, V0, L0, R)) :-
    avl_push_(V, R0, R),
    '$arg'(unify, 0, L0, LH),
    '$arg'(unify, 0, R, RH),
    '$number_sub'(RH, LH, B).
avl_push_(=, _, T, T).
avl_push_(>, V, avl(_, V0, L0, R0), avl(B, V0, L, R0)) :-
    avl_push_(V, L0, L),
    '$arg'(unify, 0, L, LH),
    '$arg'(unify, 0, R0, RH),
    '$number_sub'(RH, LH, B).


avl_balance(T, T) :-
    '$arg'(unify, 0, T, N),
    N @> -2, N @< 2.
avl_balance(
    avl(-2, V0, avl(-1, V1, L1, R1), R0),
    avl(0, V1, L1, avl(0, V0, R1, R0))
).
avl_balance(
    avl(-2, V0, avl(1, V1, L1, avl(-1, V2, L2, R2)), R0),
    avl(0, V2, avl(0, V1, L1, L2), avl(1, V0, R2, R0))
).
avl_balance(
    avl(-2, V0, avl(1, V1, L1, avl(0, V2, L2, R2)), R0),
    avl(0, V2, avl(0, V1, L1, L2), avl(0, V0, R2, R0))
).
avl_balance(
    avl(-2, V0, avl(1, V1, L1, avl(1, V2, L2, R2)), R0),
    avl(0, V2, avl(-1, V1, L1, L2), avl(0, V0, R2, R0))
).
avl_balance(
    avl(2, V0, L0, avl(1, V1, L1, R1)),
    avl(0, V1, avl(0, V0, L0, L1), R1)
).
avl_balance(
    avl(2, V0, L0, avl(1, V1, avl(-1, V2, L2, R2), R1)),
    avl(0, V2, avl(1, V1, L0, L2), avl(0, V0, R2, R1))
).
avl_balance(
    avl(2, V0, L0, avl(1, V1, avl(0, V2, L2, R2), R1)),
    avl(0, V2, avl(0, V1, L0, L2), avl(0, V0, R2, R1))
).
avl_balance(
    avl(2, V0, L0, avl(1, V1, avl(1, V2, L2, R2), R1)),
    avl(0, V2, avl(0, V1, L0, L2), avl(-1, V0, R2, R1))
).
avl_balance(T, _) :-
    throw(T).
