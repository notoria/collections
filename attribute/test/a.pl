:- module(a, [a/2]).
:- use_module(library(atts)).
:- use_module(library(dcgs)).
:- use_module(library(format), [portray_clause/2]).

:- attribute(a/1).

verify_attributes(V0, V1, []) :-
    (   get_atts(V0, +a(T0))
    ->  portray_clause(user_error, put(a/1)),
        (   var(V1)
        ->  put_atts(V1, +a(T0))
        ;   true
        )
    ;   throw(verifying(a/1))
    ).

attribute_goal(V, G) :-
    phrase(attribute_goals(V), [G]).

attribute_goals(V) -->
    (   { get_atts(V, +a(T)) }
    ->  { put_atts(V, -a(_)) },
        [a:a(V, T)]
    ;   []
    ).

a(V, T) :-
    put_atts(W, +a(T)),
    V = W.

o0(V, T) :-
    put_atts(W, +a(T)),
    V = W.

o1(V, T) :-
    put_atts(W, +a(T)),
    W = V.

o2(V, T) :-
    put_atts(V, +a(T)).
