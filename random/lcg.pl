:- library("list").
:- op(950, fx, *). *(_). goal_expansion(*_, true).

init(S0) :-
    init(1, S0).

init(Seed, s(A,C,M,Rs0,Rs)) :-
    A = 1103515245,
    C = 12345,
    Qs0 = [Seed],
    list_length(_30, 30),
    list_foldl(c0, _30, Qs0, Qs1),
    list_length(_3, 3),
    list_foldl(c1, _3, Qs1, Qs2),
    list_length(_310, 310),
    list_foldl(c2, _310, Qs2, Qs3),
    list_length(Qs3, 344),
    list_reversed(Qs3, Qs),
    list_append(Qs, Rs, Rs0).

c0(_, [R0|Rs0], [R,R0|Rs0]) :-
    '$integer_mul'(16807, R0, R1),
    '$integer_ddqr'(floor, R1, 2147483647, _, R).

c1(_, Rs0, [R|Rs0]) :-
    '$list_skip_max'(30, 30, Rs0, [R|_]).

c2(_, Rs0, [R|Rs0]) :-
    '$list_skip_max'(30, 30, Rs0, [A|_]),
    '$list_skip_max'(2, 2, Rs0, [B|_]),
    '$integer_add'(A, B, R0),
    '$integer_ddqr'(floor, R0, 2147483648, _, R).

next(N, s(A,C,M,[_|Rs0],[R|Rs]), s(A,C,M,Rs0,Rs)) :-
    '$list_skip_max'(312, 312, Rs0, [R0|_]), % 344-31-1=313-1
    '$list_skip_max'(340, 340, Rs0, [R1|_]), % 344-3-1=341-1
    '$integer_add'(R0, R1, R2),
    '$integer_ddqr'(floor, R2, 2147483648, _, R),
    '$integer_shr'(1, R, N).
