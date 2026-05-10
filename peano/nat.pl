nat(0).
nat(s(X)) :-
    nat(X).

add(0, B, B).
add(s(A), B, s(C)) :-
    add(A, B, C).
