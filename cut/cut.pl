cut([], []).
cut([_], []).
cut([L|Ls0], Ls) :-
    Ls0 = [_|_],
    cut_(L, Ls0, [], Ls).

cut_(_, [], Ls, Ls).
cut_(P, [L|Ls0], Ls1, Ls) :-
    P = L,
    cut_(P, Ls0, [L|Ls1], Ls).
cut_(P, [L|Ls0], Ls1, Ls) :-
    P \= L,
    cut_(L, Ls0, Ls1, Ls).

n_cut(Ls, N) :-
    n_cut_(Ls, 0, N).

n_cut_([], N, N) :- !.
n_cut_(Ls0, N0, N) :-
    cut(Ls0, Ls),
    N1 is N0 + 1,
    n_cut_(Ls, N1, N).
