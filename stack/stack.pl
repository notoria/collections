:- module(stack, [is_stack/1, stack/1]).

:- use_module(library(atts)).
:- use_module(library(dcgs)).

% Define attribute.
:- attribute stack/1.

% Define unification.
verify_attributes(Var0, Var1, []) :-
    get_atts(Var0, stack(Type0)),
    (   var(Var1) -> get_atts(Var1, stack(must)), Type = must
    ;   Type = Type0
    ),
    (   Type = can -> is_stack(Var1)
    ;   Type = must -> stack(Var1)
    ).

% Define 'printing'
attribute_goals(Var) -->
    (   { get_atts(Var, stack(can)) } -> []
    ;   { get_atts(Var, stack(must)) } -> [stack(Var)]
    ;   []
    ),
    { var(Var) -> put_atts(Var, -stack(_)) }. % Remove the attribute?

is_stack(Ls) :- var(Ls), !, put_atts(Ls, stack(can)).
is_stack([]).
is_stack([_|Ls]) :- is_stack(Ls).

stack(Ls) :- var(Ls), !, put_atts(Ls, stack(must)).
stack([]) :- !.
stack([_|Ls]) :- stack(Ls), !.
stack(Ls) :- nonvar(Ls), !, throw(error(type_error(stack, Ls), unknown(Ls)-1)).

extend_([], Ls, Ls).
extend_([L|Ls0], Ls1, [L|Ls2]) :- extend_(Ls0, Ls1, Ls2).

extend(A, B, C) :-
    (   nonvar(A), \+ stack(A) -> throw(error(type_error(stack, A), extend/3))
    ;   nonvar(B), \+ stack(B) -> throw(error(type_error(stack, B), extend/3))
    ;   nonvar(C), \+ stack(C) -> throw(error(type_error(stack, C), extend/3))
    ;   extend_(A, B, C)
    ).
