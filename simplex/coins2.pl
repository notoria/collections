:- use_module(simplex).
:- use_module(library(dcgs)).

:- op(950, fy, *). *_.

coins(S) :-
    gen_state(S0),
    coins(S0, S).

coins -->
    constraint([c1, 5*c5, 20*c20] = 111),
    % constraint([c1, 5*c5] = 111),
    constraint([c1] =< 3),
    constraint([c5] =< 20),
    constraint([c20] =< 10),
    constraint([c1] >= 0),
    constraint([c5] >= 0),
    constraint([c20] >= 0),
    constraint(integral(c1)),
    % constraint(integral(c5)),
    constraint(integral(c20)),
    minimize([c1, c5, c20]).
    % minimize([c1, c5]).

test(S) :-
    coins(S),
    variable_value(S, c1, C1),
    variable_value(S, c5, C5),
    variable_value(S, c20, C20),
    writeq(C1), nl,
    writeq(C5), nl,
    writeq(C20), nl,
    true.
