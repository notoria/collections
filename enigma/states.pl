:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).


alphabet(_).

state(S0, S), [S] --> [S0].

% rotor_dom(0..25).
rotate_one(V, R) --> [U], { V #= (U + R) mod 26 }.
