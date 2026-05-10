:- module(digraph, []).

% :- use_module(library(dif)).
% :- use_module(library(reif)).

:- use_module(library(dcgs)).

member([A|_], A).
member([_|As], A) :-
    member(As, A).

map(_, []).
map(G_1, [A|As]) :-
    call(G_1, A),
    map(G_1, As).

path(g(Vs, Es), V0, V) -->
    [V0, V1],
    {   member(Vs, V0),
        member(Es, V0-V1)
    },
    path_(Es, V1, [V1, V0], V).

path_(_, V, _, V) --> [].
path_(Es, V0, Vs, V) -->
    [V1],
    { member(Es, V0-V1), \+ member(Vs, V1) },
    % { member(Es, V0-V1), map(dif(V1), Vs) },
    path_(Es, V1, [V1|Vs], V).
