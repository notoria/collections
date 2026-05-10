:- library("list").

% Continued Fraction Expansion.
% Page 90, Combinatorial Optimization, Theory and Algorithms.

cfe(M/N, Es) :-
    '$integer'(M),
    '$integer'(N),
    list_foldl('@cfe', Es, s(M,N,0,1,1,0), s(_,0,_,_,_,_)), !.

'@cfe'(Q, s(M0,N0,U0,U1,V0,V1), s(N0,N,U1,U,V1,V)) :-
    N0 @>= 0,
    '$integer_ddqr'(floor, M0, N0, Q, N),
    '$integer_mul'(Q, U1, U2), '$integer_add'(U2, U0, U),
    '$integer_mul'(Q, V1, V2), '$integer_add'(V2, V0, V).

rcfe([E|Es], M/N) :-
    '@rcfe'(Es, M0, N),
    '$integer_mul'(N, E, M1),
    '$integer_add'(M0, M1, M).

'@rcfe'([], 0, 1).
'@rcfe'([E|Es], M, N) :-
    '@rcfe'(Es, M0, N0),
    '$integer_mul'(N0, E, M1),
    '$integer_add'(M0, M1, N),
    M = N0.

sub(N, S0, S) :-
    '$integer_add'(N, S, S0).
