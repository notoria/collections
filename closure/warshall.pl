node_edges_closure(Node, Edges, Closure) :-
    warshall_fixpoint(Edges, [], [Node], Closure).

warshall_fixpoint(Edges, Nodes0, Nodes1, Nodes) :-
    Nodes0 \= Nodes1, !,
    findall(Y, (element(Nodes0, X), adjacent(Edges, X, Y)), Nodes2, Nodes1),
    sort(Nodes2, Nodes3),
    warshall_fixpoint(Edges, Nodes1, Nodes3, Nodes) :-
warshall_fixpoint(Edges, Nodes, Nodes, Nodes).
