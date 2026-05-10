:- library("list.pl").
:- library("dcg.pl").
:- library("pio.pl").
:- library("format.pl").
:- include("dot.pl").
:- library("reif.pl").

identity(E) --> [E].

foldl(G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


path(VVss, V0, V) --> '@path'([], VVss, V0, V).

'@path'(Ws, VVss, V, V) --> [V].
'@path'(Ws, VVss, V0, V) -->
    [V0],
    {   list_element(VVss, V0-Vs0),
        list_element(Vs0, V1),
        list_map(dif(V1), Ws)
    },
    '@path'([V0|Ws], VVss, V1, V).

without_vertex(V, G0, G) :-
    phrase(without_vertex(V, G0), G).

without_vertex(V, VVss) -->
    map('@without_vertex'(V), VVss).

'@without_vertex'(V, V-Vs) --> !.
'@without_vertex'(V0, V-Vs0) -->
    { list_select(V0, Vs0, Vs) }, !,
    [V-Vs].
'@without_vertex'(V0, V-Vs) --> [V-Vs].

single_vertices([]) --> [].
single_vertices([V-[]|VVss]) --> !, [V], single_vertices(VVss).
single_vertices([_|VVss]) --> single_vertices(VVss).

% S = S0 \ T
diff(T, S0, S) :-
    list_append(T, S0, S1), % S1 = T union S0
    '$uniques'(S1, S2),
    list_append(T, S, S2). % S = S2 \ T

% S = T inter S0
inter(T, S0, S) :-
    list_append(T, S0, S1),
    '$singles'(S1, S2),
    diff(S2, S1, S3),
    '$uniques'(S3, S).
% inter(T, S0, S) :-
%     diff(T, S0, S1), % S1 = S0 \ T
%     diff(S0, T, S2), % S2 = T \ S0
%     list_append(T, S0, S3), % S3 = T union S0
%     '$uniques'(S3, S4),
%     diff(S1, S4, S5), % S5 = S4 \ S1
%     diff(S2, S5, S). % S = S5 \ S2

keep(V, G0, G) :-
    phrase(map(keep(V), G0), G1),
    list_map(term_arg0(0), G1, Vs),
    phrase(map(keep_vertices(Vs), G1), G).

keep(V, V-Vs) --> !, [V-Vs].
keep(V, V0-Vs) --> { list_element(Vs, V) }, !, [V0-Vs].
keep(_, _) --> [].

keep_vertices(Vs0, V-Vs1) --> { list_element(Vs0, V), inter(Vs0, Vs1, Vs) }, !, [V-Vs].
keep_vertices(_, _) --> [].

ancestors(Vs0, G0, G) :-
    phrase(ancestors([], Vs0, G0), G).

ancestors(Us0, [], G) --> [].
ancestors(Us0, [V0|Vs0], G) -->
    foldl(ancestors([V0|Vs0]), G, [], Vs1),
    {   list_append([V0|Vs0], Us0, Us1),
        '$uniques'(Us1, Us),
        '$uniques'(Vs1, Vs2),
        diff(Us, Vs2, Vs)
    },
    ancestors(Us, Vs, G).

ancestors(Vs0, V-Vs, S0, S) -->
    { list_element(Vs0, V) }, !,
    { list_append(Vs, S0, S) },
    [V-Vs].
ancestors(Vs0, V-Vs, S, S) --> [].

mask(Ms, V-Vs0) --> { list_element(Ms, V), inter(Ms, Vs0, Vs) }, !, [V-Vs].
mask(_, _) --> [].

pair_key_value(K-V, K, V).

% converse_graph/2
transpose_graph(G0, G) :-
    phrase(map('@transpose_graph', G0), G1),
    '@merge_graph'(G1, G2),
    list_map(pair_key_value, G2, Vs, Vss0),
    list_map('$sort'(@<), Vss0, Vss),
    list_equisized(G2, G3),
    list_map(pair_key_value, G3, Vs, Vss),
    '$sort'(@<, G3, G).

'@transpose_graph'(V-Vs) --> [V-[]], map('@transpose_graph'(V), Vs).

'@transpose_graph'(V0, V) --> [V-[V0]].

'@merge_graph'(G0, G) :-
    list_foldl(list_select, [V-Vs0,V-Vs1], G0, G1), !,
    list_append(Vs0, Vs1, Vs),
    '@merge_graph'([V-Vs|G1], G).
'@merge_graph'(G, G).

descendants(Ds, G0, G) :-
    transpose_graph(G0, G1),
    ancestors(Ds, G1, G2),
    transpose_graph(G2, G).
    % findall(V, '@descendant'(Ds, G0, V), Vs0),
    % '$uniques'(Vs0, Vs),
    % phrase(map(mask(Vs), G0), G).

'@descendant'(Ds, G, V) :-
    list_element(G, V0-_),
    once((phrase(path(G, V0, D), _), list_element(Ds, D))),
    V = V0.

descendants(N, Ds, G0, G) :-
    N @> 0,
    findall(V, '@descendant'(N, Ds, G0, V), Vs0),
    '$uniques'(Vs0, Vs),
    phrase(map(mask(Vs), G0), G).

'@descendant'(N, Ds, G, V) :-
    list_element(G, V0-_),
    between(0, N, L),
    list_length(Vs, L),
    once((phrase(path(G, V0, D), Vs), list_element(Ds, D))),
    V = V0.

edges(V-Vs, Cs0, Cs) :-
    term_from_chars(type(V,Vs0), [], Cs0, Cs),
    '$sort'(@<, Vs0, Vs).

complete(F, G) :-
    findall(V-[], '@complete'(F, V), G0, F),
    '$sort'(@<, G0, G).

'@complete'(F, V) :-
    list_element(F, _-Vs),
    list_element(Vs, V),
    \+ list_element(F, V-_).

keep_0(V) --> { list_append("prolog", _, V) }, !.
keep_0(V) --> [V].

:- flag(occurs_check, false).

full :-
    phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/type3.pl"), !,
    list_foldl(edges, F, Cs0, "\n"), !,
    complete(F, G),
    phrase(dot(G), Cs),
    list_map(put_char(user_output), Cs).

plot :-
    phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/type4.pl"), !,
    list_foldl(edges, F, Cs0, "\n"), !,
    complete(F, G0),
    phrase(single_vertices(G0), Vs0), phrase(map(keep_0, Vs0), Vs1),
    list_foldl(without_vertex, Vs1, G0, G1),
    transpose_graph(G1, G2),
    phrase(single_vertices(G2), Vs2), phrase(map(keep_0, Vs2), Vs3),
    list_foldl(without_vertex, Vs3, G2, G3),
    transpose_graph(G3, G4),
    G = G4,
    phrase(dot(G), Cs),
    list_map(put_char(user_output), Cs).

% RUST_LOG=warn /tmp/ordines -t halt plot -g plot | sed -e 's/\\/\\\\/g' > /tmp/digraph.gv; cat /tmp/digraph.gv | dot -Tsvg > /tmp/digraph.svg
