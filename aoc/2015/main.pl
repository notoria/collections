:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

answer(1) :-
    format("Nothing\n", []).

answer(2) :-
    format("Nothing\n", []).
