:- module(trap, [trap/2]).
:- use_module(library(atts)).
:- use_module(library(lists), [maplist/2]).
:- use_module(library(dcgs)).
:- use_module(library(format), [portray_clause/2]).

:- attribute(trap/1).

verify_attributes(V0, V1, []) :-
    % (   get_atts(V0, +trap(Vs0)), var(V1), get_atts(V1, +trap(Vs1))
    % ->  maplist(trap_remove, [V1|Vs1]),
    %     maplist(trap_remove, [V0|Vs0])
    % ;   get_atts(V0, +trap(Vs0)), var(V1)
    % ->  put_atts(V1, +trap(Vs0))
    % ;   true
    % ).
    (   get_atts(V0, +trap(Vs0))
    ->  (   var(V1), get_atts(V1, +trap(Vs1))
        ->  maplist(trap_remove, [V1|Vs1]),
            maplist(trap_remove, [V0|Vs0])
        ;   var(V1)
        ->  put_atts(V1, +trap(Vs0))
        ;   maplist(trap_remove, [V0|Vs0])
        )
    ;   portray_clause(user_error, trap(removed))
    ).

attribute_goal(V, G) :-
    phrase(attribute_goals(V), [G]).

attribute_goals(V) -->
    (   { get_atts(V, +trap(Vs)) }
    ->  { put_atts(V, -trap(_)) },
        [trap:trap(V, Vs)]
    ;   []
    ).

trap_remove(V) :-
    put_atts(V, -trap(_)).

trap(V, Vs) :-
    put_atts(W, +trap(Vs)),
    V = W.
