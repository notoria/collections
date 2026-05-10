:- use_module(library(clpz)).

% https://www.youtube.com/watch?v=FZLofckPu4A&feature=youtu.be
% Argument Indexing in Prolog.

n_factorial(N, F) :-
    zcompare(Ord, 0, N),
    n_factorial_(Ord, N, F).

n_factorial_(=, _, 1).
n_factorial_(<, N, F) :-
    N #> 0,
    N1 #= N-1,
    F #= N*F1,
    n_factorial(N1, F1).


/*
n_factorial(0, 1).
n_factorial(N, F) :-
    N #> 0,
    N1 #= N - 1,
    F #= N * F1,
    n_factorial(N1, F1).
% */
