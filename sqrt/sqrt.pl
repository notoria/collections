sqrt_floor(N0, N) :-
    nat(N0),
    once(loop(N0, 0, 0, N0, N)).

loop(_, X, X0, X, X) :-
    X0 @>= X.
loop(N, _, W, X0, X) :-
    step(N, X0, X1),
    loop(N, W, X0, X1, X).

step(N, X0, X) :-
    '$integer_ddqr'(floor, N, X0, Q, _),
    '$integer_add'(X0, Q, X1),
    % '$integer_ddqr'(floor, X1, 2, X, _).
    '$integer_shr'(1, X1, X).

nat(N) :-
    '$variable'(N), !,
    '@nats'(0, N).
nat(N) :-
    '$integer'(N),
    N @>= 0.

'@nats'(N, N).
'@nats'(N0, N) :-
    '$integer_add'(N0, 1, N1),
    '@nats'(N1, N).

test :-
    sqrt_floor(N, S0),
    '$integer_add'(1, S0, S),
    '$integer_mul'(S0, S0, M0),
    '$integer_mul'(S, S, M),
    \+ (M0 @=< N, N @< M),
    '$list_map'('$write_atomic'(user_output), [N,'\n']),
    halt.
