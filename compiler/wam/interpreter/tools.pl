put(N, T, S0, S) :-
    term_functor(S0, A/M),
    term_functor(S, A/M),
    % arg0(N, T, S0, S).
    % rst0(N, S0, S), arg0(N, S, T).
    fold(put_(N, T, S0, S), 0, M), !.

put_(N, T, S0, S, M0, M) :-
    arg0(M0, S, A),
    '$term_compare'(R, N, M0, _, _), put_eq_(R, N, M0, T, A, S0),
    % if_(N = M0, A = T, arg0(M0, S0, A)), % Slow.
    succ(M0, M).

put_eq_(<, _, M0, _, A, S0) :-
    arg0(M0, S0, A).
put_eq_(=, _, _, T, T, _).
put_eq_(>, _, M0, _, A, S0) :-
    arg0(M0, S0, A).

put_(N, T, S0, S, =, M, M).
put_(N, T, S0, S, <, M0, M) :-
    if_(N = M0, arg
    succ(M0, M1),
    put_(N, T, S0, S, M1, M).

