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
    '$uniques'(Vs1, Vs).
    % list_sorted(@<, Vs1, Vs).

graph_map(G_2, G0, G) :-
    list_map(vertex_map(G_2), G0, G1),
    '$uniques'(G1, G).
    % list_sorted(@<, G1, G).

pi(N/A) --> term_to_chars(N/A, [ops(true)]).

:- flag(occurs_check, false).

xref :-
    phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/data.pl"), !,
    term_from_chars(graph(G0), [], Cs0, _),
    list_foldl(without_vertex, [], G0, G1),
    phrase(single_vertices(G1), Vs0),
    list_foldl(list_without_, [], Vs0, Vs1),
    portray_clause(user_error, Vs1),
    list_foldl(without_vertex, Vs1, G1, G2),
    G = G2,
    phrase(dot(pi, G), Cs),
    list_map(put_char(user_output), Cs).
% RUST_LOG=warn =time -p ordines -t halt -l plot -g xref | sed -e 's/\\/\\\\/g' > /tmp/xref.gv; cat /tmp/xref.gv | dot -Tsvg > /tmp/xref.svg

clpb :-
    phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/data.pl"), !,
    term_from_chars(graph(G0), [], Cs0, _),
    list_foldl(without_vertex, [], G0, G1),
    phrase(single_vertices(G1), Vs0),
    list_foldl(list_without_, [], Vs0, Vs1),
    portray_clause(user_error, Vs1),
    list_foldl(without_vertex, Vs1, G1, G2),
    G = G2,
    phrase(dot(pi, G), Cs),
    list_map(put_char(user_output), Cs).
% RUST_LOG=warn =time -p ordines -t halt -l plot -l operators -g clpb | sed -e 's/\\/\\\\/g' > /tmp/clpb.gv; cat /tmp/clpb.gv | dot -Tsvg > /tmp/clpb.svg

clpz :-
    phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/data.pl"), !,
    term_from_chars(graph(G0), [], Cs0, _),
    list_foldl(without_vertex, [
            (in)/2,(ins)/2,clpz_in/2,
            (#=)/2,(#=<)/2,(#>=)/2,(#\=)/2,(#<)/2,(#>)/2,
            (cis)/2,(cis_lt)/2,(cis_leq)/2,(cis_gt)/2,(cis_geq)/2,
            get_attr/3,put_attr/3,del_attr/2,
            fd_put/3,fd_put/5,fd_get/3,fd_get/5,
            (=)/4,(=..)/4,(==)/4,(\==)/4,integer/3,nonvar/3,var/3,ground/3,true/2,false/2,(>=)/4,(=<)/4,(=:=)/4,(=\=)/4,(is)/4,(>)/4,(<)/4,(=)/6,(<)/6,(is)/6,
            must_be/2,must_be/3,can_be/2,
            instantiation_error/1,instantiation_error/2,instantiation_error/3,
            type_error/2,type_error/3,
            domain_error/2,domain_error/3,
            include/3,exclude/3,partition/4,partition/5,seq/3,state/3,state/4,
            (\+)/1,between/3,samsort/2,expand_term/2,
            phrase/2,phrase/3,duophrase/3,duophrase/5,
            member/2,
            non_monotonic/1,monotonic/2,monotonic/0
        ],
        G0, G1
    ),
    phrase(single_vertices(G1), Vs0),
    list_foldl(list_without_, [
            area/3,clear_parent/1,
            fd_var/1,fd_variable/1,
            free_node/1,
            max_product/5,min_product/5,node_lowlink/2,
            parse_reified_clpz/5,
            get_attr_/3,put_attr_/3,put_free/1,
            saturated_arc/1,single_component/1,tighten/3,
            zcompare__/3,
            trigger_props/3
        ],
        Vs0, Vs1
    ),
    portray_clause(user_error, Vs1),
    list_foldl(without_vertex, [run_propagator/4|Vs1], G1, G2),
    % G = G2,
    % descendants([indomain/1,label/1,labeling/2], G2, G), % domain,fd
    % ancestors([indomain/1,label/1,labeling/2], G2, G), % root
    % descendants([(cis)/2,(cis_lt)/2,(cis_leq)/2,(cis_gt)/2,(cis_geq)/2], G2, G), % root, bblock
    % descendants([(in)/2,(ins)/2], G2, G), % drep,domain,
    % ancestors([(in)/2,(ins)/2], G2, G), % nvalue/2,reify,element/3,automaton,circuit/1
    % descendants([(#=)/2,(#=<)/2,(#>=)/2,(#\=)/2,(#<)/2,(#>)/2], G2, G), % reinforce/1
    % ancestors([(#=)/2,(#=<)/2,(#>=)/2,(#\=)/2,(#<)/2,(#>)/2], G2, G), % zcommpare,automaton,lex_chain,sum,label(optimise),contracting/1
    % ancestors([propagator_init_trigger/2], G2, G), % bblock
    % descendants([sum/3], G2, G), % propagator_init_trigger/2 constraint_to_integer/1
    % ancestors([constrain_to_integer/1], G2, G), % small bblock
    % ancestors([kill/1], G2, G), % root, a bit of bblock
    % ancestors([contracting/1], G2, G), % root, ebblock
    % descendants([contracting/1], G2, G), % domain,fd
    % descendants([fds_sespsize/2], G2, G), % cis,domain
    % ancestors([fds_sespsize/2], G2, G), % root, ebblock
    % descendants([zcompare/3], G2, G), % propagator_init_trigger/2
    % ancestors([zcompare/3], G2, G), % root, ebblock
    % descendants([nvalue/2], G2, G), % distinct propagator_init_trigger/2
    % descendants([reify/2], G2, G), % drep domain parse_reified_clpz/5 propagator_init_trigger/2 constraint_to_integer/1
    % descendants([element/3], G2, G), % reifier propagator_init_trigger/2
    % descendants([cumulative/1], G2, G), % reifier sum/3
    % descendants([disjoint2/1], G2, G), % reifier
    % descendants([lex_chain/1], G2, G), % init_propagator/2
    % descendants([skeleton/2], G2, G), % init_propagator/2
    % descendants([init_propagator/2], G2, G), % fd
    % descendants([automaton/3], G2, G), % element/3 drep tuples_in/2
    % descendants([tuples_in/2], G2, G), % drep queue
    % descendants([serialized/2], G2, G), % propagator_init_trigger/2
    % descendants([circuit/1], G2, G), % queue distinct scc
    % descendants([all_different/1,all_distinct/1], G2, G), % queue fd scc
    % descendants([reinforce/1], G2, G), % queue fd
    % ancestors([chain/2], G2, G), % root
    % descendants([parse_clpz/3], G2, G), % root
    % descendants([gcc_global/4], G2, G), % root scc fd
    % ancestors([distinct_attach/5,neq_num/2], G2, G), % propagator_init_trigger/2
    % ancestors([put_full/3], G2, G), % propagator_init_trigger/2
    % ancestors([constraint_trigger/1,constraint_trigger/2,constraint_trigger/3,constraint_trigger/4], G2, G),
    % ancestors([trigger_prop/1,trigger_prop/3,trigger_props/3,trigger_props/4,trigger_props/6], G2, G),
    G = G2,
    phrase(dot(pi, G), Cs),
    list_map(put_char(user_output), Cs).
% RUST_LOG=warn =time -p ordines -t halt -l plot -l operators -g clpz | sed -e 's/\\/\\\\/g' > /tmp/clpz.gv; cat /tmp/clpz.gv | dot -Tsvg > /tmp/clpz.svg

z :-
    % false,
    phrase_from_file(map(identity, Cs0), [type(text)], "data.pl"), !,
    term_from_chars(graph(G0), [], Cs0, _),
    list_foldl(without_vertex, [
            (in)/2,(ins)/2,clpz_in/2,
            (#=)/2,(#=<)/2,(#>=)/2,(#\=)/2,(#<)/2,(#>)/2,
            (cis)/2,(cis_lt)/2,(cis_leq)/2,(cis_gt)/2,(cis_geq)/2,
            get_attr/3,put_attr/3,del_attr/2,
            fd_put/3,fd_put/5,fd_get/3,fd_get/5,
            (=)/4,(=..)/4,(==)/4,(\==)/4,integer/3,nonvar/3,var/3,ground/3,true/2,false/2,(>=)/4,(=<)/4,(=:=)/4,(=\=)/4,(is)/4,(>)/4,(<)/4,(=)/6,(<)/6,(is)/6,
            must_be/2,must_be/3,can_be/2,
            instantiation_error/1,instantiation_error/2,instantiation_error/3,
            type_error/2,type_error/3,
            domain_error/2,domain_error/3,
            include/3,exclude/3,partition/4,partition/5,seq/3,state/3,state/4,
            (\=)/2,(\+)/1,between/3,samsort/2,expand_term/2,
            phrase/2,phrase/3,duophrase/3,duophrase/5,
            kill/1,kill_entailed/1,
            propagators_constraint/2,
            member/2,
            non_monotonic/1,monotonic/2,monotonic/0
        ],
        G0, G1
    ),
    phrase(single_vertices(G1), Vs0),
    list_foldl(list_without_, [
            '@clpz_add'/3,'@clpz_mul'/3,mul_add/4,
            area/3,clear_parent/1,
            fd_var/1,fd_variable/1,
            free_node/1,
            max_product/5,min_product/5,node_lowlink/2,
            parse_reified_clpz/5,
            get_attr_/3,put_attr_/3,put_free/1,
            saturated_arc/1,single_component/1,tighten/3,
            zcompare__/3
        ],
        Vs0, Vs1
    ),
    portray_clause(user_error, Vs1),
    list_foldl(without_vertex, [propagate/4|Vs1], G1, G2),
    % G2 = G1,
    % descendants([indomain/1,label/1,labeling/2], G2, G), % domain,fd
    % ancestors([indomain/1,label/1,labeling/2], G2, G), % root
    G = G2,
    phrase(dot(pi, G), Cs),
    list_map(put_char(user_output), Cs).
% RUST_LOG=warn =time -p ordines -t halt -l plot -l env/clp/operators -g z | sed -e 's/\\/\\\\/g' > /tmp/clpz.gv; cat /tmp/clpz.gv | dot -Tsvg > /tmp/clpz.svg

plot :-
    % false,
    phrase_from_stream(map(identity, Cs0), user_input),
    % phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/data.pl"), !,
    term_from_chars(graph(G0), [], Cs0, _),
    % G = G0,
    phrase(single_vertices(G0), Vs0),
    portray_clause(user_error, Vs0),
    list_foldl(without_vertex, Vs0, G0, G),
    phrase(dot(pi, G), Cs),
    list_map(put_char(user_output), Cs).
% cat /tmp/data.pl | RUST_LOG=warn =time -p ordines -t halt -l plot -g plot | sed -e 's/\\/\\\\/g' > /tmp/graph.gv; cat /tmp/graph.gv | dot -Tsvg > /tmp/graph.svg
% cat graph.gv | dot -Kneato -Goverlap=prism -Tsvg > graph.svg
