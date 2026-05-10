% Source: https://stackoverflow.com/questions/68850347/how-to-implement-the-factorial-sequence-in-successor-arithmetics-for-all-argumen

nat(0).
nat(s(A)) :-
    nat(A).

add(0, A, A).
add(s(A), B, s(C)) :-
    add(A, B, C).

mul(0, _, 0).
mul(s(A), B, C) :-
    add(B, C0, C),
    mul(A, B, C0).

fact(0, s(0)).
fact(s(A), B) :-
  fact(A, B0),
  mul(s(A), B0, B).

fact2(N, F) :-
   fact2(N, F, F).

fact2(0, s(0), _).
fact2(s(A), B, s(C)) :-
    fact2(A, C0, C),
    mul(s(A), C0, B).
