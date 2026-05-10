:- use_module(simplex).
:- use_module(library(dcgs)).

:- op(950, fy, *). *_.

coins(S) :-
    gen_state(S0),
    coins(S0, S).

coins -->
    constraint([99*c(20)] = 232792560),
    constraint([c(20)] =< 232792560),
    constraint([c(20)] >= 1),
    constraint(integral(c(20))),
    minimize([c(20)]).

test(S) :-
    coins(S),
    variable_value(S, c(20), C20),
    writeq(C20), nl,
    true.
