:- library("is").
:- library("list").
:- library("format").

solve :-
    N = 100,
    list_length(Ns, N),
    Ns = [1|_],
    list_chain(succ, Ns),
    list_map(sqr, Ns, Ss),
    list_foldl(sum, Ns, 0, S0),
    list_foldl(sum, Ss, 0, S1),
    S is S0*S0-S1,
    portray_clause(user_error, S).

sum(N, S0, S) :-
    S is N+S0.

sqr(N0, N) :-
    N is N0*N0.
