:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

% position(Cs) --> position_(Cs, 0).
% position_([], _) --> [].
% position_([C|Cs], N0) --> position_(C, N0, N), position_(Cs, N).
% position_('(', N0, N) --> [N], { N is N0 + 1 }.
% position_(')', N0, N) --> [N], { N is N0 - 1 }.

pos(Is, N) :-
    pos_(Is, 0, N).

pos_([], N, N).
pos_([I|Is], N0, N) :-
    next(I, N0, N1),
    pos_(Is, N1, N).

next('(', N0, N) :-
    N is N0 + 1.
next(')', N0, N) :-
    N is N0 - 1.

pairs(Ls, Ps) :-
    same_length(Ls, Ps),
    phrase(index(Ls), Ps).

index(Ls) --> index_(0, Ls).
index_(_, []) --> [].
index_(N0, [L|Ls]) --> [N0-L], { N is N0 + 1 }, index_(N, Ls).

answer(1) :-
    phrase_from_file(seq(Cs), 'inputs/input01a'), !,
    pos(Cs, N),
    format("Floor: ~d\n", [N]).

answer(2) :-
    phrase_from_file(seq(Cs), 'inputs/input01a'), !,
    phrase(position(Cs), Ns),
    pairs(Ns, Ps),
    member(P0- -1, Ps), !, % First occurrence.
    P is P0 + 1,
    format("Position: ~d\n", [P]).
