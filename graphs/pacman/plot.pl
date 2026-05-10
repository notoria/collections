:- library("avlt").
:- library("list").
:- library("dcg").
:- library("pio").
:- library("format").
:- include("dot").
:- library("reif").
:- op(950, fx, *). *(_). goal_expansion(*_, true).


difs([]).
difs([E|Es]) :-
    list_map(dif(E), Es),
    difs(Es).

list_without_(_, [], []).
list_without_(E, [E0|Es], Fs0) :-
    if_(E=E0, Fs = Fs0, [E0|Fs] = Fs0),
    list_without_(E, Es, Fs).

identity(E) --> [E].

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

% S = S0 \ T
diff(T, S0, S) :-
    list_append(T, S0, S1),
    '$uniques'(S1, S2), % S2 = T union S0
    list_append(T, S, S2). % S = S2 \ T

% S = T \/ S0
union(T, S0, S) :-
    list_append(T, S0, S1),
    '$uniques'(S1, S).

% S = T /\ S0
inter(T, S0, S) :-
    list_append(T, S0, S1),
    '$singles'(S1, S2),
    diff(S2, S1, S3),
    '$uniques'(S3, S).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("fold").

% CVs: C-Vs -> []
% VVss: V -> C-Vss
'@dijkstra2'(>, _, _, _, VVss-CVs, VVss-CVs).
'@dijkstra2'(=, Vs, V, C, VVss0-CVs0, VVss-CVs) :-
    avlt_search(VVss0, V, C-Vss0),
    list_append(Vss0, [Vs], Vss),
    avlt_insert(V, C-Vss, VVss0, VVss),
    avlt_insert(C-Vs, [], CVs0, CVs).
'@dijkstra2'(<, Vs, V, C, VVss0-CVs0, VVss-CVs) :-
    avlt_insert(V, C-[Vs], VVss0, VVss),
    avlt_insert(C-Vs, [], CVs0, CVs).

'@dijkstra1'(C0, Vs0, V1, VVss0-CVs0, VVss-CVs) :-
    '$integer_add'(1, C0, C1),
    list_append(Vs0, [V1], Vs1),
    if_(avlt_member(VVss0, V1), avlt_search(VVss0, V1, C2-_), succ(C1, C2)),
    term_compare(O, C1, C2),
    '@dijkstra2'(O, Vs1, V1, C1, VVss0-CVs0, VVss-CVs).

'@dijkstra0'(G, VVss0-CVs0, VVss-CVs) :-
    avlt_remove_minimum(C0-Vs0, [], CVs0, CVs1),
    list_last(Vs0, V0),
    once(list_element(G, V0-Vs1)),
    list_foldl('@dijkstra1'(C0, Vs0), Vs1, VVss0-CVs1, VVss-CVs).

'@dijkstra0'(C0, CVs, Vss, Vss) :-
    avlt_minimum(CVs, C-_, _),
    C0 @< C.

dijkstra(G, Vss, V0, V) :-
    Vs0 = [V0],
    avlt_empty(T),
    avlt_insert(V0, 0-[Vs0], T, VVss0),
    avlt_insert(0-Vs0, [], T, CVs0),
    foldl('@dijkstra0'(G), VVss0-CVs0, VVss-CVs),
    % avlt_list(in, lr, entry, VVss, _VVss), portray_clause(user_error, _VVss),
    % avlt_list(in, lr, key, CVs, _CVs), portray_clause(user_error, _CVs),
    avlt_search(VVss, V, C1-Vss1),
    if_(avlt_empty(CVs), Vss2 = Vss1, '@dijkstra0'(C1, CVs, Vss1, Vss2)),
    !,
    Vss = Vss2.

'@dijkstra_full'(V, _-Vss, [V-Vss|S], S).

dijkstra(G, V0, VVss) :-
    Vs0 = [V0],
    avlt_empty(T),
    avlt_insert(V0, 0-[Vs0], T, VVss0),
    avlt_insert(0-Vs0, [], T, CVs0),
    foldl('@dijkstra0'(G), VVss0-CVs0, VVss1-T),
    !,
    avlt_fold(in, lr, '@dijkstra_full', VVss1, VVss, []).

test_dijkstra :-
    graph(G0),
    ancestors(["mesa"], G0, G),
    list_map(list_element(G), [V0-_,V-_]),
    dif(V0, V),
    % portray_clause(user_error, V0-V),
    \+ dijkstra(G, _, V0, V), %0
    phrase(path(G, V0, V), Vs0), %0
    % dijkstra(G, Vss, V0, V), %1
    % list_element(Vss, Vs0), %1
    % \+ phrase(path(G, V0, V), Vs0), %1
    % dijkstra(G, Vss, V0, V), %2
    % list_map(list_equisized(Vs0), Vss), %2
    % phrase(path(G, V0, V), Vs0), %2
    % \+ list_element(Vss, Vs0), %2
    portray_clause(user_output, [V0,Vs0,V]),
    halt(1).

'@path'(G, _Us0, V, V) --> [V], { list_element(G, V-_) }.
'@path'(G, Us0, V0, V) -->
    [V0],
    {   list_element(G, V0-Vs0),
        list_element(Vs0, V1),
        \+ avlt_search(Us0, V1, _),
        avlt_insert(V1, [], Us0, Us)
    },
    '@path'(G, Us, V1, V).

path(G, V0, V) --> { avlt_empty(Us) }, '@path'(G, Us, V0, V).


'@without_vertex'(V, V-_Vs) --> !.
'@without_vertex'(V0, V-Vs0) -->
    { list_select(V0, Vs0, Vs) }, !,
    [V-Vs].
'@without_vertex'(_V0, V-Vs) --> [V-Vs].

without_vertex(V, VVss) -->
    map('@without_vertex'(V), VVss).

without_vertex(V, G0, G) :-
    phrase(without_vertex(V, G0), G).


single_vertices([]) --> [].
single_vertices([V-[]|VVss]) --> !, [V], single_vertices(VVss).
single_vertices([_|VVss]) --> single_vertices(VVss).


keep(V, V-Vs) --> !, [V-Vs].
keep(V, V0-Vs) --> { list_element(Vs, V) }, !, [V0-Vs].
keep(_, _) --> [].

keep(V, G0, G) :-
    phrase(map(keep(V), G0), G1),
    list_map(term_arg0(0), G1, Vs),
    phrase(map(keep_vertices(Vs), G1), G).

keep_vertices(Vs0, V-Vs1) -->
    { list_element(Vs0, V), inter(Vs0, Vs1, Vs) }, !,
    [V-Vs].
keep_vertices(_, _) --> [].

descendants(Vs0, V-Vs, S0, S) -->
    { list_element(Vs0, V) }, !,
    { list_append(Vs, S0, S) },
    [V-Vs].
descendants(_Vs0, _V-_Vs, S, S) --> [].

descendants(_Us0, [], _) --> [].
descendants(Us0, [V0|Vs0], G) -->
    foldl(descendants([V0|Vs0]), G, [], Vs1),
    {   list_append([V0|Vs0], Us0, Us1),
        '$uniques'(Us1, Us),
        '$uniques'(Vs1, Vs2),
        diff(Us, Vs2, Vs)
    },
    descendants(Us, Vs, G).

descendants(Vs0, G0, G) :-
    phrase(descendants([], Vs0, G0), G).

mask(Ms, V-Vs0) --> { list_element(Ms, V), inter(Ms, Vs0, Vs) }, !, [V-Vs].
mask(_, _) --> [].

pair_key_value(K-V, K, V).

'@graph_transposed'(V0, V) --> [V-[V0]].

'@graph_transposed'(V-Vs) --> [V-[]], map('@graph_transposed'(V), Vs).

graph_transposed(G0, G) :-
    phrase(map('@graph_transposed', G0), G1),
    graph_merge([], G1, G).

'@graph_merge'(V-Vs0, G0, G) :-
    if_(avlt_member(G0, V), avlt_search(G0, V, Vs1), Vs1 = []),
    list_append(Vs0, Vs1, Vs),
    avlt_insert(V, Vs, G0, G).

graph_merge(G0, G1, G) :-
    list_append(G0, G1, G2),
    %
    avlt_empty(G3),
    list_foldl('@graph_merge', G2, G3, G4),
    avlt_list(in, lr, entry, G4, G5),
    %
    list_map(pair_key_value, G5, Vs, Vss0),
    list_map('$sort'(@<), Vss0, Vss),
    list_equisized(G5, G),
    list_map(pair_key_value, G, Vs, Vss).

ancestors(Ds, G0, G) :-
    graph_transposed(G0, G1),
    descendants(Ds, G1, G2),
    graph_transposed(G2, G).
    % findall(V, '@ancestor'(Ds, G0, V), Vs0),
    % '$uniques'(Vs0, Vs),
    % phrase(map(mask(Vs), G0), G).

'@@ancestor'(Ds, G, V) :-
    phrase(path(G, V, D), _),
    list_element(Ds, D), !.

'@ancestor'(Ds, G, V) :-
    list_element(G, V0-_),
    '@@ancestor'(Ds, G, V0),
    % once((phrase(path(G, V0, D), _), list_element(Ds, D))),
    V = V0.

'@ancestor'(N, Ds, G, V) :-
    list_element(G, V0-_),
    integer_between(0, N, L),
    list_length(Vs, L),
    once((phrase(path(G, V0, D), Vs), list_element(Ds, D))),
    V = V0.

ancestors(N, Ds, G0, G) :-
    N @> 0,
    findall(V, '@ancestor'(N, Ds, G0, V), Vs0),
    '$uniques'(Vs0, Vs),
    phrase(map(mask(Vs), G0), G).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

vertex_map(G_2, V0-Vs0, V-Vs) :-
    call(G_2, V0, V),
    list_map(G_2, Vs0, Vs1),
    % '$uniques'(Vs1, Vs).
    list_sorted(@<, Vs1, Vs).

graph_map(G_2, G0, G) :-
    list_map(vertex_map(G_2), G0, G1),
    % '$uniques'(G1, G).
    list_sorted(@<, G1, G).

% transitive reduction
graph_reduce(G0, G) :-
    list_foldl('@graph_reduce3', G0, G0, G1),
    portray_clause(user_error, reduce3),
    % G = G1.
    list_foldl('@graph_reduce', G1, G1, G).

% '@graph_reduce3'(V0-Vs0, G0, G) :-
%     % findall(V1, (list_element(Vs0, V1), once(phrase(path(G0, V0, V1), [_,_,_]))), Vs1),
%     findall(V1, (phrase(path(G0, V0, V1), [_,_,_]), list_element(Vs0, V1)), Vs1),
%     list_sorted(@<, Vs1, Vs2),
%     list_length(Vs2, Vn),
%     portray_clause(user_error, r(V0,Vn)),
%     list_foldl(list_select, Vs2, Vs0, Vs),
%     list_map(graph_replace(V0, Vs), G0, G).
'@graph_reduce3'(V-Vs, G0, G) :-
    list_foldl('@graph_reduce3'(V), Vs, G0, G).

'@graph_reduce3'(V0, V1, G0, G) :-
    dif(V0, V1),
    list_element(G0, V0-Vs0),
    list_without_(V1, Vs0, Vs1),
    % \+ phrase(path(G0, V1, V0), _),
    \+ dijkstra(G0, _, V1, V0),
    list_map(graph_replace(V0, Vs1), G0, G1),
    Vs = [_,_,_],
    phrase(path(G1, V0, V1), Vs),
    !,
    portray_clause(user_error, trim3(V0,Vs,V1)),
    G = G1.
'@graph_reduce3'(_, _, G, G).

'@graph_reduce'(V-Vs, G0, G) :-
    list_foldl('@graph_reduce'(V), Vs, G0, G).

'@graph_reduce'(V0, V1, G0, G) :-
    dif(V0, V1),
    list_element(G0, V0-Vs0),
    list_without_(V1, Vs0, Vs1),
    % \+ phrase(path(G0, V1, V0), _),
    \+ dijkstra(G0, _, V1, V0),
    list_map(graph_replace(V0, Vs1), G0, G1),
    % list_length(G0, Gn), integer_between(3, 4, Vn), list_length(Vs, Vn),
    Vs = [_,_,_|_],
    % phrase(path(G1, V0, V1), Vs),
    dijkstra(G1, Vss, V0, V1), list_element(Vss, Vs),
    !,
    portray_clause(user_error, trim(V0,Vs,V1)),
    G = G1.
'@graph_reduce'(_, _, G, G).

graph_replace(V0, Vs0, V-Vs1, V-Vs) :-
    if_(V0=V, Vs = Vs0, Vs = Vs1).

'@graph_sorted1'(V-Vs, s(N,V-Vs)) :-
    list_length(Vs, N).

graph_sorted1(G0, G) :-
    list_map('@graph_sorted1', G0, G1),
    list_sorted(@>=, G1, G2),
    list_map(term_arg0(1), G2, G).

'@graph_sorted0'(V-Vs0, V-Vs) :-
    list_sorted(@=<, Vs0, Vs).

graph_sorted0(G0, G) :-
    list_map('@graph_sorted0', G0, G1),
    list_sorted(@=<, G1, G).

% pi(N/A) --> term_to_chars(N/A, [ops(true)]).

name(Cs) --> { atom_chars(A, Cs) }, term_to_chars(A, []).

:- flag(occurs_check, false).

tfc(T, S0, S) :-
    '$token_from_chars'(text, T, _, S0, S).

extract(Ts0, V-Vs) :-
    list_element(Ts0, V-Ts),
    list_element(Ts, "links"-Vs0),
    list_sorted(@=<, Vs0, Vs).

'@stat'(V-Vs, Vn-V) :-
    list_length(Vs, Vn).

statistic(G0) :-
    list_length(G0, Gn),
    portray_clause(user_error, graph_size(Gn)),
    graph_transposed(G0, G),
    list_map('@stat', G, Ds0),
    list_sorted(@>=, Ds0, Ds1),
    list_length(Ds, 48),
    list_append(Ds, _, Ds1),
    list_map(portray_clause(user_error), Ds).

pacgraph0 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "pacgraph.pl"), !,
    % once(list_foldl(tfc, Ts, Cs0, [])),
    term_from_chars(Ts0, [], Cs0, _),
    findall(V-Vs, extract(Ts0, V-Vs), G0),
    list_sorted(@=<, G0, G),
    term_to_chars(graph(G), [ops(true),dquote(true)], Cs, ".\n"),
    phrase_to_file(map(identity, Cs), [type(text)], "graph0.pl").
% RUST_LOG=warn =time -p ordines -t halt -l plot -g pacgraph0

pacgraph :-
    phrase_from_file(map(identity, Cs0), [type(text)], "pacgraph.pl"), !,
    % once(list_foldl(tfc, Ts, Cs0, [])),
    term_from_chars(Ts0, [], Cs0, _),
    findall(V-Vs, extract(Ts0, V-Vs), G0),
    list_sorted(@=<, G0, G1),
    graph_reduce(G1, G),
    term_to_chars(graph(G), [ops(true),dquote(true)], Cs, ".\n"),
    phrase_to_file(map(identity, Cs), [type(text)], "graph.pl").
% Very slow: ~1h10
% RUST_LOG=warn =time -p ordines -t halt -l plot -g pacgraph

pactree_read(Si, Ts0) :-
    stream_read(Si, [], T), !,
    [T|Ts] = Ts0,
    pactree_read(Si, Ts).
pactree_read(_Si, []).

'@pactree_graph'([V|Vs0], V-Vs) :-
    list_sorted(@<, Vs0, Vs).

pactree_graph(Ts, G) :-
    list_map('@pactree_graph', Ts, G0),
    list_sorted(@=<, G0, G).

'@pactree_augment'(V-Vs, S0, S) :-
    list_length(Vs, Vn),
    % '$integer_add'(W, Vn, 0),
    avlt_insert(V, Vn, S0, S).

'@pactree_augment'(M, V, W+V) :-
    avlt_search(M, V, W).

pactree_augment(G0, G) :-
    graph_transposed(G0, T),
    avlt_empty(M0), list_foldl('@pactree_augment', T, M0, M),
    graph_map('@pactree_augment'(M), G0, G1),
    list_sorted(@>=, G1, G).

pactree0 :-
    stream_from_file("pactree.pl", [read], [], Si),
    pactree_read(Si, Ts),
    stream_close(Si, []),
    pactree_graph(Ts, G),
    term_to_chars(graph(G), [ops(true),dquote(true)], Cs, ".\n"),
    phrase_to_file(map(identity, Cs), [type(text)], "graph0.pl").
% RUST_LOG=warn =time -p ordines -t halt -l plot -g pactree0

pactree :-
    stream_from_file("pactree.pl", [read], [], Si),
    pactree_read(Si, Ts),
    stream_close(Si, []),
    pactree_graph(Ts, G0),
    % graph_reduce(G0, G), %0
    pactree_augment(G0, G1), %2
    % list_map(portray_clause(user_output), G1),
    graph_reduce(G1, G2), %2
    graph_map(term_arg0(1), G2, G), %2
    % graph_transposed(G0, G1), %1
    % graph_sorted1(G1, G2), %1
    % graph_reduce(G2, G3), %1
    % graph_transposed(G3, G4), %1
    % graph_sorted0(G4, G), %1
    term_to_chars(graph(G), [ops(true),dquote(true)], Cs, ".\n"),
    phrase_to_file(map(identity, Cs), [type(text)], "graph.pl").
% Very slow: ~6h10
% RUST_LOG=warn =time -p ordines -t halt -l plot -g pactree

graph0(G) :-
    phrase_from_file(map(identity, Cs), [type(text)], "graph0.pl"), !,
    term_from_chars(graph(G), [], Cs, _).

graph(G) :-
    phrase_from_file(map(identity, Cs), [type(text)], "graph.pl"), !,
    term_from_chars(graph(G), [], Cs, _).

plot :-
    % graph,
    phrase_from_file(map(identity, Cs0), [type(text)], "graph.pl"), !,
    term_from_chars(graph(G0), [], Cs0, _),
    % statistic(G0),
    list_foldl(
        without_vertex,
        % [],
        ["iana-etc","filesystem","linux-api-headers","glibc"],
        G0,
        G1
    ),
    phrase(single_vertices(G1), Vs0),
    list_foldl(list_without_, [], Vs0, Vs1),
    portray_clause(user_error, Vs1),
    list_foldl(without_vertex, [], G1, G2),
    % descendants(["nethack"], G2, G),
    % ancestors(["mesa"], G2, G),
    descendants(["linux-firmware"], G2, G),
    % graph_reduce(G3, G),
    % G = G2,
    phrase(dot(name, G), Cs),
    list_map(put_char(user_output), Cs).
% RUST_LOG=warn =time -p ordines -t halt -l plot -g plot > /tmp/graph.gv; cat /tmp/graph.gv | dot -Tsvg > /tmp/graph.svg

% cat graph.gv | dot -Kneato -Goverlap=prism -Tsvg > graph.svg
