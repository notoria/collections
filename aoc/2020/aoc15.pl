:- module(main, []).

:- use_module(library(debug)).
:- use_module(library(lists)).

list_pairs([], _, []).
list_pairs([L|Ls0], N0, [L-N0|Ls]) :-
    N is N0 + 1,
    list_pairs(Ls0, N, Ls).

game(I, Ls0, N) :-
    length(Ls0, L),
    list_pairs(Ls0, 1, Ps0),
    reverse(Ps0, [Prev-L|RevPs0]),
    play(L, I, Prev, RevPs0, N).

play(L, L, N, _, N).
play(I0, L, Prev, Ls0, N) :-
    I0 < L,
    I is I0 + 1,
    (   select(Prev-Pos, Ls0, Ls1) ->
        C is I0 - Pos,
        play(I, L, C, [Prev-I0|Ls1], N)
    ;   play(I, L, 0, [Prev-I0|Ls0], N)
    ).

% ?- main:game(2020, [9, 19, 1, 6, 0, 5, 4], N).
% ?- main:game(30000000, [9, 19, 1, 6, 0, 5, 4], N).  % Impossible.
