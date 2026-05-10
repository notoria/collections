%:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module('simplex').

amounts(S) :-
    gen_state(S0),
    amounts(S0, S).

amounts -->
    constraint([215*a, 275*b, 335*c, 355*d, 420*e, 580*f] = 1505),
    constraint([a] =< 10),
    constraint([b] =< 10),
    constraint([c] =< 10),
    constraint([d] =< 10),
    constraint([e] =< 10),
    constraint([f] =< 10),
    constraint([a] >= 0),
    constraint([b] >= 0),
    constraint([c] >= 0),
    constraint([d] >= 0),
    constraint([e] >= 0),
    constraint([f] >= 0),
    constraint(integral(f)),
    constraint(integral(a)),
    constraint(integral(b)),
    constraint(integral(c)),
    constraint(integral(d)),
    % constraint(integral(e)),
    minimize([a, b, c, d, e, f]).

solve(Amounts) :-
    amounts(S),
    variable_value(S, a, A),
    variable_value(S, b, B),
    variable_value(S, c, C),
    variable_value(S, d, D),
    variable_value(S, e, E),
    variable_value(S, f, F),
    Amounts = [A, B, C, D, E, F].
