:- module(expr, [expr/2]).

:- use_module(library(clpz)).
:- use_module(library(lists), [append/3, member/2, select/3]).

:- dynamic(set/1).

expr_([E], E).
expr_(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    (   E0 #=< E1 ->
        (   set(E0+E1) -> false
        ;   assertz(set(E0+E1)),
            expr_([E0+E1|Es2], E)
        )
    ;   (   set(E1+E0) -> false
        ;   assertz(set(E1+E0)),
            expr_([E1+E0|Es2], E)
        )
    ).
expr_(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    (   E0 #=< E1 ->
        (   set(E0*E1) -> false
        ;   assertz(set(E0*E1)),
            expr_([E0*E1|Es2], E)
        )
    ;   (   set(E1*E0) -> false
        ;   assertz(set(E1*E0)),
            expr_([E1*E0|Es2], E)
        )
    ).
expr_(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    (   (   set(E0-E1) -> false
        ;   assertz(set(E0-E1)),
            expr_([E0-E1|Es2], E)
        )
    ;   (   set(E1-E0) -> false
        ;   assertz(set(E1-E0)),
            expr_([E1-E0|Es2], E)
        )
    ).
expr_(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    X0 #= E0,
    X1 #= E1,
    (   X0 / X1 #= _,
        (   set(E0/E1) -> false
        ;   assertz(set(E0/E1)),
            expr_([E0/E1|Es2], E)
        )
    ;   X1 / X0 #= _,
        (   set(E1/E0) -> false
        ;   assertz(set(E1/E0)),
            expr_([E1/E0|Es2], E)
        )
    ).

expr([E], E).
expr(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    (   E0 #=< E1 ->
        expr([E0+E1|Es2], E)
    ;   expr([E1+E0|Es2], E)
    ).
expr(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    (   E0 #=< E1 ->
        expr([E0*E1|Es2], E)
    ;   expr([E1*E0|Es2], E)
    ).
expr(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    (   expr([E0-E1|Es2], E)
    ;   expr([E1-E0|Es2], E)
    ).
expr(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    X0 #= E0,
    X1 #= E1,
    (   X0 / X1 #= _, expr([E0/E1|Es2], E)
    ;   X1 / X0 #= _, expr([E1/E0|Es2], E)
    ).
/*
expr(Es0, E) :-
    select(E0, Es0, Es1),
    select(E1, Es1, Es2),
    % member(Op, [+, -, *, /]),
    member(Op, [*]),
    (   false, E2 =.. [Op, E0, E1]
    ;   E2 =.. [Op, E1, E0]
    ),
    expr([E2|Es2], E).
% */

/*
expr(E, [], E).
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
