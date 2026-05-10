:- library("avlt").
:- library("dcg").
:- library("list").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Dot graph manipulation
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

dot_foldl(_G__3, [], S, S) --> [].
dot_foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), dot_foldl(G__3, Es, S1, S).

dot_map(_G__1, []) --> [].
dot_map(G__1, [E|Es]) --> call(G__1, E), dot_map(G__1, Es).

dot_identity(E) --> [E].

dot(G__1, G) -->
    "strict graph G {\n",
    "    graph [bgcolor=black];\n",
    "    node [color=white fontcolor=white];\n",
    "    edge [color=white fontcolor=white];\n",
    { dot_indexer(G, Is) },
    dot_map(dot_vertex(G__1, Is), G),
    "}\n".

dot_indexer(G, Is) :-
    avlt_empty(Is0),
    list_foldl(dot_index, G, s(Is0,0), s(Is,_)).

dot_index(V-_, s(Is0,I0), s(Is,I)) :-
    avlt_insert(V, I0, Is0, Is),
    succ(I0, I).

dot_id(ID) -->
    % { number_chars(ID, Cs) },
    % dot_map(dot_identity, Cs).
    term_to_chars(ID, []).

dot_label(G__1, V) -->
    "label=\"", call(G__1, V), "\"".

dot_label(L) -->
    "label=\"", term_to_chars(L, [ops(true),dquote(true)]), "\"".

dot_vertex(G__1, Is, V-Vs) -->
    { avlt_search(Is, V, I) },
    "    ", dot_id(I), " ", "[", dot_label(G__1, V), "]", ";", "\n",
    dot_map(dot_edge(Is, I), Vs).

dot_edge(Is, I0, V) -->
    { avlt_search(Is, V, I) },
    "    ", dot_id(I0), " -- ", dot_id(I), ";", "\n".

% dot -Ksfdp -Goverlap=prism tmp.gv -Tsvg > /tmp/tmp.svg
