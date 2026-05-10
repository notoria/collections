:- library("list").

% https://oeis.org/A000110
% https://en.wikipedia.org/wiki/Partition_of_a_set#Counting_partitions

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    % list_map(dif(A), Bs),
    list_map(=(A), Cs),
    bindings(Bs).
