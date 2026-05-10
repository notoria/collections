:- use_module(simplex).
:- use_module(library(dcgs)).

coins(S) :-
    gen_state(S0),
    coins(S0, S).

coins -->
    constraint([c(1), 5*c(5), 20*c(20)] = 111),
    constraint([c(1)] =< 3),
    constraint([c(5)] =< 20),
    constraint([c(20)] =< 10),
    constraint([c(1)] >= 0),
    constraint([c(5)] >= 0),
    constraint([c(20)] >= 0),
    constraint(integral(c(20))),
    constraint(integral(c(5))),
    constraint(integral(c(1))),
    minimize([c(1), c(5), c(20)]).

test(S) :-
    coins(S),
    variable_value(S, c(1), C1),
    variable_value(S, c(5), C5),
    variable_value(S, c(20), C20),
    writeq(C1), nl,
    writeq(C5), nl,
    writeq(C20), nl,
    true.
