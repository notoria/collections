collatz_next(N0, N) :-
    '$integer_and'(1, N0, N1),
    '@collatz_next'(N1, N0, N).

'@collatz_next'(0, N0, N) :-
    '$integer_shr'(1, N0, N).
'@collatz_next'(1, N0, N) :-
    '$integer_mul'(3, N0, N1),
    '$integer_add'(1, N1, N).
