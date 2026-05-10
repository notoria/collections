:- use_module(library(clpz)).

% Continued Fraction Expansion.
% Page 90, Combinatorial Optimization, Theory and Algorithms.

cfe(P, Q, Es) :-
    cfe_(P, Q, [0, 1], [1, 0], Es).

cfe_(_, 0, _, _, []).
cfe_(P0, Q0, [G0, G1], [H0, H1], [E|Es]) :-
    Q0 #\= 0,
    E #= P0 div Q0,
    G2 #= E * G1 + G0,
    H2 #= E * H1 + H0,
    Q1 #= P0 - E * Q0,
    P1 = Q0,
    cfe_(P1, Q1, [G1, G2], [H1, H2], Es).
