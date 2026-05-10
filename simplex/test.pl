:- use_module(simplex).
:- use_module(library(dcgs)).

example(S) :-
    gen_state(S0),
    example(S0, S).

example -->
    constraint([3 * x, 2 * y, z] =< 10),
    constraint([2 * x, 5 * y, 3 * z] =< 15),
    constraint([x] >= 0),
    constraint([y] >= 0),
    constraint([z] >= 0),
    constraint(integral(x)),
    constraint(integral(y)),
    constraint(integral(z)),
    minimize([-2 * x, -3 * y, -4 * z]).

test(S) :-
    example(S),
    variable_value(S, x, X),
    variable_value(S, y, Y),
    variable_value(S, z, Z),
    writeq(X), nl,
    writeq(Y), nl,
    writeq(Z), nl,
    true.
