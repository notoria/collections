has_cut(G) :-
    variable(G), !,
    false.
has_cut(!).
has_cut((G,_)) :-
    has_cut(G).
has_cut((_,G)) :-
    has_cut(G).
has_cut((G;_)) :-
    has_cut(G).
has_cut((_;G)) :-
    has_cut(G).
has_cut((_->G)) :-
    has_cut(G).
