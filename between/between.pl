between(A, B, N) :-
    '$integer'(A),
    '$integer'(B),
    A @=< B,
    '@between'(A, B, N).

'@between'(A, B, N) :-
    '$nonvariable'(N), !,
    A @=< N,
    N @=< B.
% '@between'(A, B, N) :- % slow :(
%     '$term_compare'(R, A, B, _, _),
%     '@between'(R, A, B, N).
'@between'(A, B, N) :-
    A @< B,
    '@@between'(A, B, N).
'@between'(A, B, B).

'@between'(=, A, _, A).
'@between'(<, A, _, A).
'@between'(<, A0, B, N) :-
    '$integer_add'(1, A0, A),
    '$term_compare'(R, A, B, A, B),
    '@between'(R, A, B, N).

'@@between'(A, _, A).
'@@between'(A0, B, N) :-
    '$integer_add'(1, A0, A),
    A @< B,
    '@@between'(A, B, N).

:- include("wall_time").
:- include("inferences").

bench :-
    wall_time(inferences(test)).

test :-
    between(1, 1048576, _),
    false.
