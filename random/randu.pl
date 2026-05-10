% Lehmer random number generator.

% init(s(1,65539,2147483648)).
init(s(1,A,M)) :-
    '$integer_shl'(16, 1, A0),
    '$integer_add'(3, A0, A),
    '$integer_shl'(31, 1, M).

next(N0, s(N0,A,M), s(N,A,M)) :-
    '$integer_mul'(A, N0, N1),
    '$integer_ddqr'(floor, N1, M, _, N).
