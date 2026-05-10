add(N, X, Y, Z) :-
    '$integer_shl'(N, 1, M0),
    '$integer_add'(1, M, M0),
    '$integer_add'(X, Y, Z0),
    '$integer_and'(M, Z0, Z).

rotr(N, X0, X) :-
    '$integer_shl'(N, X0, X).

rotr(W, N, X0, X) :-
    '$integer_shl'(N, 1, M0),
    '$integer_add'(1, M, M0),

    '$integer_add'(Z, N, W),
    '$integer_shr'(N, X0, Y0),
    '$integer_shl'(Z, X0, Y1),
    '$integer_and'(M, Y1, Y2),
    '$integer_ior'(Y0, Y2, X).

rotl(W, N, X0, X) :-
    '$integer_shl'(N, 1, M0),
    '$integer_add'(1, M, M0),

    '$integer_add'(Z, N, W),
    '$integer_shl'(N, X0, Y0),
    '$integer_and'(M, Y0, Y1),
    '$integer_shr'(Z, X0, Y2),
    '$integer_ior'(Y2, Y1, X).
