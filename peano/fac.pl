nat(0).
nat(s(X)) :-
    nat(X).

less(0, s(_)).
less(s(A), s(B)) :-
    less(A, B).

add(0, B, B).
add(s(A), B, s(C)) :-
    add(A, B, C).

mul(0, _, 0).
mul(s(A), B, C) :-
    mul(A, B, D),
    add(B, D, C).

fac(0, s(0)).
fac(s(A), B) :-
    fac(A, C),
    mul(s(A), C, B).

fac0(A, B) :-
    fac(A, B, B).

fac(0, _, s(0)).
fac(s(A), s(Z), B) :-
    fac(A, Z, C),
    mul(s(A), C, B).
