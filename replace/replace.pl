:- module(replace, [replace_one/4, replace_all/4]).

% :- use_module(library(lists)).

replace_one(E, [E|Ls], F, [F|Ls]).
replace_one(E, [L|Ls], F, [L|Ms]) :-
    replace_one(E, Ls, F, Ms).

replace_all(E, [E|Ls], F, [F|Ms]) :-
    !,
    replace_all(E, Ls, F, Ms).
replace_all(E, [L|Ls], F, [L|Ms]) :-
    replace_all(E, Ls, F, Ms).
replace_all(E, [E], F, [F]).
replace_all(_, [L], _, [L]).
