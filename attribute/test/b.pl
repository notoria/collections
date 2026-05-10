:- module(b, [b/2]).
:- use_module(library(atts)).
:- use_module(library(dcgs)).
:- use_module(library(format), [portray_clause/2]).

:- attribute(b/1).

verify_attributes(V0, V1, []) :-
    (   get_atts(V0, +b(T0))
    ->  portray_clause(user_error, put(b/1)),
        (   var(V1)
        ->  put_atts(V1, +b(T0))
        ;   true
        )
    ;   throw(verifying(b/1))
    ).

attribute_goal(V, G) :-
    phrase(attribute_goals(V), [G]).

attribute_goals(V) -->
    (   { get_atts(V, +b(T)) }
    ->  { put_atts(V, -b(_)) },
        [b:b(V, T)]
    ;   []
    ).

b(V, T) :-
    put_atts(W, +b(T)),
    V = W.
