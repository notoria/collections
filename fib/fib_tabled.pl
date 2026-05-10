:- use_module(library(clpz)).
:- use_module(library(tabling)).

:- table fib/2. % Not that good, use with caution.

fib(0, 0).
fib(1, 1).
fib(N, F) :-
    N #> 1,
    N1 #= N - 1,
    N2 #= N - 2,
    % F #= F1 + F2, % with table, this is worse.
    fib(N1, F1),
    fib(N2, F2),
    F #= F1 + F2, % without table.
    true.
