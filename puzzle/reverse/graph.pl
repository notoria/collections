:- library("list").

generate_vertex(N, Es) :-
    succ(N0, N),
    list_length(Es0, N),
    list_chain(succ, [0|Es0]),
    between(2, N0, En),
    list_length(Es, En),
    list_foldl(list_select, Es, Es0, _).

generate_vertex(M) :-
    call_nth(generate_vertex(M, Es), N),
    succ(N0, N),
    writeq(vertex(N0,Es)),
    '$write_atomic'(user_output, '.\n'),
    false.

:- include("vertex").
:- include("puzzle").

generate_edge(M) :-
    vertex(N0, V0),
    phrase(edge(M, V0, V), _, _),
    vertex(N, V),
    writeq(edge(N0,N)),
    '$write_atomic'(user_output, '.\n'),
    false.

:- include("edge").

gv :-
    phrase(gv, Cs),
    list_map(list_map('$write_atomic'(user_output)), [Cs,"\n"]).

id(E) --> [E].

map(G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

gv -->
    "strict graph {\n",
    "  graph [bgcolor=black];\n",
    "  node [color=white,fontcolor=white];\n",
    "  edge [color=white];\n",
    gv_vertices,
    gv_edges,
    "}".

gv_vertex(V) --> { '$integer_chars'(V, Cs) }, map(id, Cs).

gv_vertices -->
    { findall(V-L, vertex(V, L), VLs) },
    map(gv_lvertex, VLs).

gv_lvertex(V-L) -->
    { edge(V, _) ; edge(_, V) }, !,
    { write_to_chars(L, [ops(true)], Cs) },
    "  ", gv_vertex(V),
    " [label=\"", map(id, Cs), "\"];\n".
gv_lvertex(V-L) --> [].

gv_edges -->
    { findall(V, vertex(V, _), Vs) },
    map(gv_edge, Vs).

gv_edge(V0) -->
    { findall(V, edge(V0, V), Vs), dif(Vs, []) }, !,
    "  ", gv_vertex(V0), " -- {", map(gv_svertex, Vs), " }\n".
gv_edge(V0) --> [].

gv_svertex(V) --> " ", gv_vertex(V).
