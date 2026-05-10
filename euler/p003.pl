:- library("is").
:- library("list").
:- library("format").

solve :-
    N = 600851475143,
    findall(D, factor(N, D), Ds),
    list_foldl(max, Ds, 0, S),
    portray_clause(user_output, S).

max(I, S0, S) :-
    S is max(I,S0).

factor(N, D) :-
    between(2, N, D0),
    N mod D0 =:= 0, !,
    '@factor'(N, D0, D).

'@factor'(_N, D, D).
'@factor'(N0, D0, D) :-
    N is N0 div D0,
    factor(N, D).
