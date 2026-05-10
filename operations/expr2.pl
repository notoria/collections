:- module(expr, []).

:- use_module(library(clpz)).
:- use_module(library(lists), [append/3, member/2]).

expr(E, [], E).
/*
expr(E0, [M|Ms], E) :-
    expr(E0+M, Ms, E).
expr(E0, [M|Ms], E) :-
    expr(E0*M, Ms, E).
% */
%/*
expr(E0, [M|Ms], E) :-
    member(O, [+, *]),
    E1 =.. [O, E0, M],
    expr(E1, Ms, E).
expr(E0, [M|Ms], E) :-
    member(O, [-, /]),
    E1 =.. [O, E0, M],
    E1 #= _,
    expr(E1, Ms, E).
expr(E0, [M|Ms], E) :-
    member(O, [-, /]),
    E1 =.. [O, M, E0],
    (   O == (/) ->
        E1 #= _
    ;   true
    ),
    expr(E1, Ms, E).
% */

expression([M|Ms], E) :-
    expr(M, Ms, E).

:- use_module(library(charsio)).

nice_expression(E0, E) :-
    write_term_to_chars(E0, [], Cs0),
    append(Cs0, ".", Cs),
    read_term_from_chars(Cs, E).
