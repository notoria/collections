:- use_module(library(debug)).
:- use_module(library(clpz)).

fold(G_2, S, S).
fold(G_2, S0, S) :-
    call(G_2, S0, S1),
    fold(G_2, S1, S).

fib(N, F) :-
    fold(fib_(N, F), s(0, 0, 1), s(N, F, _)).

fib_(N, F, s(N0, F0, F1), s(N1, F1, F2)) :-
    #N0 #< #N,
    #F0 #=< #F,
    #N1 #= 1+ #N0,
    #F2 #= #F0+ #F1.

fibonacci(N, F):-
    zcompare(C, 0, N),
    fibonacci(C, N, F, 0, 0, 1).

fibonacci(=, N, F, N, F, _).
fibonacci(<, N, F, N0, F0, F1):-
    #N0 #< #N,
    #F0 #=< #F,
    #N1 #= 1+ #N0,
    #F2 #= #F0+ #F1,
    zcompare(C, N1, N),
    fibonacci(C, N, F, N1, F1, F2).
