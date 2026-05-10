:- library("fold").

fib(N, F) :-
    variable(N),
    variable(F),
    throw(error(instantiation_error,fib/2)).
    % foldl(fib_(N, F), s(0, 0, 1), s(N, F, _)).
fib(N, F) :-
    foldl(fib_(N, F), s(0, 0, 1), s(N, F, _)), !.

fib_(N, F, s(N0, F0, F1), s(N1, F1, F2)) :-
    constraint(N0, F0, N, F), !, % Cut for GC.
    '$integer_add'(1, N0, N1),
    '$integer_add'(F0, F1, F2).

constraint(N0, F0, N, F) :-
    nonvariable(N),
    N0 @< N.
constraint(N0, F0, N, F) :-
    nonvariable(F),
    F0 @=< F.

fibonacci(N, F) :-
    variable(N),
    variable(F), !,
    foldl('$integer_add'(1), 0, N),
    fibonacci(N, F, 0, 0, 1).
fibonacci(N, F) :-
    fibonacci(N, F, 0, 0, 1).

fibonacci(N, F, N, F, _).
fibonacci(N, F, N0, F0, F1) :-
    once(constraint(N0, F0, N, F)),
    '$integer_add'(1, N0, N1),
    '$integer_add'(F0, F1, F2),
    fibonacci(N, F, N1, F1, F2).
