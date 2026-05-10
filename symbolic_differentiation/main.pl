d(X, X, 1) :-
    atom(X), !.
d(_, N, 0) :-
    atomic(N), !.
d(X, A0+B0, S) :-
    d(X, A0, A),
    d(X, B0, B),
    ss(A+B, S).
d(X, A0*B0, S) :-
    d(X, A0, A),
    d(X, B0, B),
    ss(A0*B+A*B0, S).

ss(S0, S) :-
    s(S0, S1),
    ss(S0, S1, S), !.
ss(S, S, S).
ss(_, S0, S) :-
    s(S0, S1),
    ss(S0, S1, S).

s(X, X) :-
    atomic(X), !.
s(A+0, A).
s(0+A, A).
s(_*0, 0).
s(0*_, 0).
s(A*1, A).
s(1*A, A).
s(A+A, 2*A).
s(A+B, B+A) :-
    atom(A),
    number(B).
s(A*B, B*A) :-
    atom(A),
    number(B).
s(A+B+C, A+C+B) :-
    atom(B),
    number(C).
s(A*B*C, A*C*B) :-
    atom(B),
    number(C).
s(A0+B0, C) :-
    s(A0, A),
    s(B0, B),
    c(A+B, C).
s(A0*B0, C) :-
    s(A0, A),
    s(B0, B),
    c(A*B, C).

c(A+B, C) :-
    number(A),
    number(B), !,
    C is A+B.
c(A*B, C) :-
    number(A),
    number(B), !,
    C is A*B.
c(A, A).
