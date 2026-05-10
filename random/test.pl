:- library("format").
:- library("random").

random(N, S0, S) :-
    random_next(N1, S0, S1),
    '@random'(N, N1, S1, S).

'@random'(N, N, S, S).
'@random'(N, _, S0, S) :-
    random_next(N1, S0, S1),
    '@random'(N, N1, S1, S).

test :-
    random_init(S0),
    random(N, S0, _),
    portray_clause(user_output, N).
