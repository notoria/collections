cmp(_O, A, _B) :-
    var(A), !.
cmp(_O, _A, B) :-
    var(B), !.
cmp(O, A, B) :-
    compare(O, A, B).

partition([], _, [], []).
partition([X|Xs], A, [X|Ys], Zs) :-
    compare(<, X, A),
    partition(Xs, A, Ys, Zs).
partition([X|Xs], A, [X|Ys], Zs) :-
    compare(=, X, A),
    partition(Xs, A, Ys, Zs).
partition([X|Xs], A, Ys, [X|Zs]) :-
    compare(>, X, A),
    partition(Xs, A, Ys, Zs).

partition2([], _, [], []).
partition2([X|Xs], A, Ys, Zs) :-
    cmp(O, X, A),
    partition2_(O, X, Xs, A, Ys, Zs).

partition2_(<, X, Xs, A, [X|Ys], Zs) :-
    partition2(Xs, A, Ys, Zs).
partition2_(=, X, Xs, A, [X|Ys], Zs) :-
    partition2(Xs, A, Ys, Zs).
partition2_(>, X, Xs, A, Ys, [X|Zs]) :-
    partition2(Xs, A, Ys, Zs).
