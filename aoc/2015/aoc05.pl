:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

line([L]) --> [L], { dif(L, '\n') }.
line([L|Ls]) --> [L], { dif(L, '\n') },  line(Ls).

lines([]) --> [].
lines([L|Ls]) --> line(L), "\n", lines(Ls).
lines([L]) --> line(L).

... --> [].
... --> [_], ... .

count([], _, N, N).
count([L|Ls], Vs, N0, N) :-
    (   member(L, Vs) ->
        N1 is N0 + 1,
        count(Ls, Vs, N1, N)
    ;   count(Ls, Vs, N0, N)
    ).

win2([], []).
win2([W|Ws], [W|Ls]) :-
    phrase((..., [X, X], ...), W), !,
    win2(Ws, Ls).
win2([_|Ws], Ls) :-
    win2(Ws, Ls).

answer(1) :-
    phrase_from_file(lines(Ls), 'inputs/input05'),
    bagof(
        L,
        M^(
            member(L, Ls),
            \+(
                member(M, ["ab", "cd", "pq", "xy"]),
                once(phrase((..., M, ...), L))
            )
        ),
        Ms
    ),
    bagof(L, N^(member(L, Ms), count(L, "aeiou", 0, N), N >= 3), Ns),
    bagof(L, X^(member(L, Ns), once(phrase((..., [X, X], ...), L))), Os),
    length(Os, O),
    format("Length: ~d\n", [O]).

answer(2) :-
    phrase_from_file(lines(Ls), 'inputs/input05'),
    bagof(
        L,
        A^B^X^Y^(
            member(L, Ls),
            once(phrase((..., [A, B], ..., [A, B], ...), L)),
            once(phrase((..., [X, Y, X], ...), L))
        ),
        Ms
    ),
    length(Ms, M),
    format("Length: ~d\n", [M]).
