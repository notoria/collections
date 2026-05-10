:- use_module(library(lists)).

% Mixtus page 103.
bagof(X, Goal, L) :-
    free_variables(X^Goal, Freevars),
    findall(Freevars-X, Goal, List),
    keysort(List, Listsorted),
    group_pairs(Listsorted, Listgrouped),
    member(Freevars-L, Listgrouped).

free_variables(T^VG, Vs) :-
    term_variables(T, Vs0),
    vgoal(VG, Vs1, G),

vgoal(G0, [], G).
    \+ subsumes_term(_^_, G0), !,
    G = G0.
vgoal(V^VG, [V|Vs], G) :-
    vgoal(VG, Vs, G).
