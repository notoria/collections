:- library("is").
:- library("list").
:- library("format").

solve :-
    N is 2^1000,
    number_chars(N, Cs),
    list_map(char_number, Cs, Ns),
    list_foldl(sum, Ns, 0, S),
    portray_clause(user_output, S).

sum(N, S0, S) :-
    S is N+S0.

char_number(C, N) :-
    char_code(C, N0),
    N is N0-0'0.
