:- library("is").
:- library("list").
:- library("format").

solve :-
    findall(N, palindromic(N), Ns),
    list_foldl(max, Ns, 0, S),
    % portray_clause(user_error, Ns),
    portray_clause(user_output, S).

max(N, S0, S) :-
    S is max(N,S0).

palindromic(N) :-
    between(100, 999, P),
    between(  P, 999, Q),
    N is P*Q,
    number_chars(N, Cs),
    list_reversed(Cs, Cs).
