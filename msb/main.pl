:- library("fold").

msb(N0, R) :-
    '$integer'(N0),
    N0 @>= 0,
    '$integer_shr'(1, N0, N),
    foldl('@msb', s(N,0), s(0,R)), !.

'@msb'(s(N0,R0), s(N,R)) :-
    dif(N0, 0),
    '$integer_shr'(1, N0, N),
    '$integer_add'(1, R0, R).
