:- library("is").
:- library("list").
:- library("format").

% Analysis: https://blog.dreamshire.com/project-euler-145/

% Too slow.
solve :-
    M = 100000000,
    % M = 1000000000,
    countall(test(M), S0),
    S is 2*S0,
    portray_clause(user_output, S).

test(L) :-
    between(0, L, N0),
    integer_reversed(N0, N1),
    N0 @=< N1,
    N is N0+N1,
    number_chars(N, Cs),
    list_map(list_element("13579"), Cs).

integer_reversed(N0, N) :-
    number_chars(N0, Cs0),
    list_last(Cs0, C),
    dif(C, '0'),
    list_reversed(Cs0, Cs),
    number_chars(N, Cs).
