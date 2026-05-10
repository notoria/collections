:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pio)).
:- use_module(library(format)).

:- op(950, fx, *). *_. goal_expansion(*_, true).

% Read the data.
space --> " ", space.
space --> "".

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

lines([L|Ls]) --> seq(L), "\n", lines(Ls),
    { \+ member('\n', L) }.
lines([]) --> [].

graph(S1-S2) --> space, seq(S1), space, ":", space, vertices(S2), space.

vertices([]) --> [].
vertices([V|Vs]) --> seq(V), space, ",", space, vertices(Vs).
vertices([V]) --> seq(V).

% Testing.

merge_vertices(Vs, Ws, Xs) :-
    append(Vs, Ws, Xs0),
    sort(Xs0, Xs).

merge_edges(As, Bs) :-
    merge_edges_(As, [], Bs1),
    keysort(Bs1, Bs).

merge_edges_([], Cs, Cs).
merge_edges_([A|As0], Bs0, Cs) :-
    U-Vs = A,
    (   select(U-Ws, As0, As1) ->
        merge_vertices(Vs, Ws, Xs),
        append([U-Xs], As1, As),
        Bs = Bs0
    ;   append([A], Bs0, Bs),
        As = As0
    ),
    merge_edges_(As, Bs, Cs).

create_edges([], []).
create_edges([_], []).
create_edges(Vs0, Es) :-
    Vs = [_,_|_],
    findall(V-Vs, select(V, Vs0, Vs), Es).

gossip(G0, G) :-
    gossip_(G0, [], G).

gossip_([], G, G).
gossip_([E|Es], G0, G) :-
    U-Vs1 = E,
    (   select(U, Vs1, Vs)
    ->  true
    ;   Vs = Vs1
    ),
    create_edges(Vs, G1),
    append([E|G0], G1, G2),
    merge_edges(G2, G3),
    gossip_(Es, G3, G).

limit_gossip(G, G) :-
    gossip(G, G).
limit_gossip(G0, G) :-
    gossip(G0, G1),
    limit_gossip(G1, G).

build_graph(G, L) :- phrase(graph(G), L).

output(G) :-
    maplist(portray_clause, G).

test :-
    once((
        phrase_from_file(lines(Ls), 'g.txt'),
        maplist(build_graph, G1, Ls)
    )),
    limit_gossip(G1, G),
    output(G),
    halt.

:- initialization(test).
