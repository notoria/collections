:- library("list").

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    list_map(=(A), Bs),
    bindings(Cs).

