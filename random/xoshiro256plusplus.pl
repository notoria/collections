init(s(1,0,0,1)).

next(N, s(P0,P1,P2,P3), s(Q0,Q1,Q2,Q3)) :-
    '$integer_shl'(64, 1, B64),

    '$integer_add'(P0, P3, N0),
    '$integer_ddqr'(floor, N0, B64, _, N1),
    rotl(23, N1, N2),
    '$integer_add'(P0, N2, N3),
    '$integer_ddqr'(floor, N3, B64, _, N),

    '$integer_shl'(17, P1, T0),
    '$integer_ddqr'(floor, T0, B64, _, T),

    '$integer_xor'(P0, P2, P4),
    '$integer_xor'(P1, P3, P5),
    '$integer_xor'(P4, P1, Q1),
    '$integer_xor'(P5, P0, Q0),

    '$integer_xor'(P4, T, Q2),

    rotl(45, P5, Q3).

rotl(K, X0, X) :-
    % X = (X0 << K) | (X0 >> (64 - K))
    '$integer_add'(K, L, 64),
    '$integer_shl'(K, X0, X1),
    '$integer_shr'(L, X0, X2),
    '$integer_or'(X1, X2, X3),
    '$integer_shl'(64, 1, B64),
    '$integer_ddqr'(floor, X3, B64, _, X).

add64(N, S0, S) :-
    '$integer_add'(N, S0, S1),
    '$integer_shl'(64, 1, B64),
    '$integer_ddqr'(floor, S1, B64, _, S).

/*
loop(_, N, N).
loop(S0, _, N) :-
    next(N0, S0, S),
    loop(S, N0, N).

loop :-
    init(S0),
    next(N0, S0, S),
    loop(S, N0, N),
    portray_clause(user_output, N),
    false.

test :-
    init(S0),
    list_foldl(next, _, S0, _),
    false.
*/
