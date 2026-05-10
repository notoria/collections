:- library("is").
:- library("list").
:- library("format").

solve :-
    N = 1000,
    list_length(Ns0, N),
    Ns0 = [1|_],
    list_chain(succ, Ns0),
    list_map(self_power, Ns0, Ns),
    list_foldl(sum, Ns, 0, S0),
    S is S0 mod 10^10,
    portray_clause(user_output, S).

self_power(N0, N) :-
    N is N0^N0.

sum(N, S0, S) :-
    S is N+S0.
