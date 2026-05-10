list_map(G_1, []).
list_map(G_1, [E|Es]) :-
    call(G_1, E),
    list_map(G_1, Es).

data(0, term([])).
data(1, term([2|0])).
data(1, term([2|1])).
data(2, goal(1)).

pf_data([]/0, 0).
pf_data('.'/2, 1).
