:- module(d, [d/2]).
:- use_module(library(atts)).
:- use_module(library(lists), [maplist/2]).
:- use_module(library(dcgs)).
:- use_module(library(format), [portray_clause/2]).

:- attribute(d/1).

verify_attributes(V0, V1, []) :-
    (   get_atts(V0, +d(N0))
    ->  put_atts(V0, -d(_)),
        (   var(V1), get_atts(V1, +d(N1))
        ->  N is 2^N0+2^N1,
            put_atts(V1, +d(N))
        ;   var(V1)
        ->  N1 is N0+1,
            put_atts(V1, +d(N0))
        ;   nonvar(V1)
        )
    ;   portray_clause(user_error, d(absent))
    ).

attribute_goal(V, G) :-
    phrase(attribute_goals(V), [G]).

attribute_goals(V) -->
    (   { get_atts(V, +d(N)) }
    ->  { put_atts(V, -d(_)) },
        [d:d(V, N)]
    ;   []
    ).

d_remove(V) :-
    put_atts(V, -d(_)).

d(V, N) :-
    put_atts(W, +d(N)),
    V = W.
