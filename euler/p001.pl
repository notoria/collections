:- library("is").
:- library("list").
:- library("format").

solve :-
    findall(N, divisible([3,5], 1000, N), Ns),
    list_foldl(sum, Ns, 0, S),
    portray_clause(user_output, S).

sum(I, S0, S) :-
    S is I+S0.

divisible(Ds, L, N) :-
    succ(L0, L),
    between(0, L0, N),
    '@divisible'(Ds, N).

'@divisible'(Ds, N) :-
    list_element(Ds, D),
    N mod D =:= 0, !.
