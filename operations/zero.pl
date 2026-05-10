:- use_module(library(clpz)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(expr).

run :-
    setof(
        E,
        %(   expr([1, 2, 3, 4], E),
        (   expr([3, 3, 8, 8], E),
        % (   expr([1, 2, 3, 4, 5, 6, 7, 8, 9], E),
            E #= 24
        ),
        Es
    ),
    maplist(portray_clause, Es).
