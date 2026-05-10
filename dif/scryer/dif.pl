:- module(dif2, [dif2/2]).
:- use_module(library(atts)).
:- use_module(library(dcgs)).
:- use_module(library(lists), [
    append/2,append/3,maplist/2,maplist/3,member/2,select/3,reverse/2
]).

element(Es, E) :-
    member(E, Es).

map(_, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

% equations(X, Y) --> call('@equations'(X, Y)).
% 
% '@equations'(X, Y, Eqs0, Eqs) :-
%     phrase('@equations'(Eqs0, X, Y), Eqs0, Eqs).

equations(X, Y, Es0, Es) :-
    phrase('@equations'(Es0, X, Y), Es0, Es).

'@equations'(Es0, X, Y) -->
    (   { X == Y }
    ->  []
    ;   { nonvar(X), nonvar(Y) }
    ->  {   functor(X, N, A), functor(Y, N, A),
            X =.. [N|Xs0], Y =.. [N|Ys0]
        },
        map('@equations'(Es0), Xs0, Ys0)
    ;   { element([X=Y,Y=X], E), \+ maplist(\==(E), Es0) }
    ->  []
    ;   [X=Y]
    ).

% unsafe_goal(Vs, G_0) -->
%     (   { call(G_0), maplist(var, Vs), term_variables(Vs, Vs) }
%     ->  []
%     ;   [G_0]
%     ).

:- attribute(difs/1).

differ(V0, V1) -->
    (   { get_atts(V0, +difs(Ps0)) }
    ->  (   { var(V1) }
        ->  (   { get_atts(V1, +difs(Ps1)) }
            ->  { append(Ps0, Ps1, Ps) },
                [maplist(dif_trigger, Ps)]
            ;   { put_atts(V1, +difs(Ps0)) }
            )
        ;   [maplist(dif_trigger, Ps0)]
        )
    ;   { var(V1), get_atts(V1, +difs(Ps1)) }
    ->  [maplist(dif_trigger, Ps1)]
    ;   { throw(dif) }
    ).

verify_attributes(V0, V1, Gs) :-
    phrase(differ(V0, V1), Gs).

dif_trigger(X-Y) :-
    term_variables(X-Y, Vs),
    maplist(dif_remove(X-Y), Vs),
    dif_weak(X, Y).

attribute_goal(V, G) :-
    phrase(differed(V), Gs),
    reverse(Gs, [R|Rs]),
    foldl(dif_conjunction, Rs, R, G).

attribute_goals(V) --> differed(V).

differed(V) -->
    { get_atts(V, +difs(Ps)) },
    map(dif_goal, Ps).

dif_goal(X-Y) -->
    { term_variables(X-Y, Vs), maplist(dif_remove(X-Y), Vs) },
    [dif2:dif2(X,Y)].

dif_insert(X-Y, V) :-
    (   get_atts(V, +difs(Ps0))
    ->  (   select(P0, Ps0, Ps),
            element([X-Y,Y-X], P),
            P0 == P
        ->  true
        ;   Ps = Ps0
        )
    ;   Ps = []
    ),
    put_atts(V, +difs([X-Y|Ps])).

dif_remove(X-Y, V) :-
    (   get_atts(V, +difs(Ps0)),
        select(P0, Ps0, Ps),
        element([X-Y,Y-X], P),
        P == P0
    ->  '@dif_remove'(Ps, V)
    ;   true
    ).

'@dif_remove'([], V) :-
    put_atts(V, -difs(_)).
'@dif_remove'([P|Ps], V) :-
    put_atts(V, +difs([P|Ps])).

dif_weak(X, Y) :-
    X \== Y,
    (   X \= Y
    ->  true
    ;   (   (acyclic_term(X) ; acyclic_term(Y)),
            phrase(equations(X, Y), [X0=Y0])
        ->  P = X0-Y0
        ;   P = X-Y
        ),
        term_variables(P, Vs),
        maplist(dif_insert(P), Vs)
    ).

dif2(X, Y) :-
    X \== Y,
    (   X \= Y
    ->  true
    ;   (   (acyclic_term(X) ; acyclic_term(Y)),
            phrase(equations(X, Y), [X0=Y0])
        ->  P = X0-Y0
        ;   P = X-Y
        ),
        term_variables(P, Vs),
        maplist(dif_pair, Vs, Pss),
        append(Pss, Ps),
        maplist(dif_insert(P), Vs),
        maplist(dif_trigger, Ps)
    ).

dif_pair(V, Ps0) :-
    (   get_atts(V, +difs(Ps))
    ->  Ps0 = Ps
    ;   Ps0 = []
    ).

dif_conjunction(G, S, (G,S)).

foldl(_, [], S, S).
foldl(G_3, [E|Es], S0, S) :-
    call(G_3, E, S0, S1),
    foldl(G_3, Es, S1, S).
