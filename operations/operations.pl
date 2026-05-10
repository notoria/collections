:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

op(+).
% op(-).
% op(*).
% op(/).
% op(rdiv).

operation(O) --> [O], { op(O) }.

expr_(E) --> [E].
expr_(E) --> operation(O), expr_(E0), expr_(E1), { E =.. [O, E0, E1] }.

expr(Vs, E) :-
    length(Vs, N0),
    Vs \= [],
    N is 2 * N0 - 1,
    length(As, N),
    phrase(expr_(E), As),
    term_variables(E, Vs).
