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

% graph_trim(G0, G) :-
%     false,
%     list_element(G0, V0-Vs0),
%     list_element(Vs0, V1),
%     phrase(path(G0, V0, V1), [_,_,_|_]), !,
%     portray_clause(user_error, trim(V0,V1)),
%     list_without_(V1, Vs0, Vs1),
%     list_map(graph_replace(V0, Vs1), G0, G1),
%     graph_trim(G1, G).
graph_trim(G0, G) :-
    list_element(G0, V0-Vs0),
    list_select(V1, Vs0, Vs1),
    dif(V0, V1),
    list_map(graph_replace(V0, Vs1), G0, G1),
    phrase(path(G1, V0, V1), [_,_,_|_]), !,
    portray_clause(user_error, trim(V0,V1)),
    graph_trim(G1, G).
graph_trim(G, G).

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

% :- library("avlt").

graph_scc(G, Cs) :-
    avlt_empty(Is0),
    list_map(term_arg0(0), G, Vs),
    S0 = [],
    P0 = [],
    Cs0 = [],
    list_foldl('@graph_scc'(G), Vs, s(0,Is0,S0,P0,Cs0), s(_,_,[],[],Cs)).

'@graph_scc'(G, V, Q0, Q) :-
    term_arg0(1, Q0, Is0),
    \+ avlt_search(Is0, V, _), !,
    *portray_clause(user_error, scc(V)),
    s(I0,Is0,S0,P0,Cs0) = Q0,
    term_arg0(0, Q0, I0),
    term_arg0(1, Q0, Is0),
    avlt_insert(V, I0, Is0, Is1),
    succ(I0, I1),
    term_arg0(2, Q0, S0),
    term_arg0(3, Q0, P0),
    S1 = [V|S0],
    P1 = [V|P0],
    Q1 = s(I1,Is1,S1,P1,Cs0),
    list_element(G, V-Vs),
    list_foldl('@graph_scc_loop'(G), Vs, Q1, Q2),
    term_arg0(3, Q2, [V0|_]),
    if_(V=V0, '@graph_scc_make'(V, Q2, Q), Q = Q2),
    *portray_clause(user_error, scc(done)).
'@graph_scc'(_, _, Q, Q).

'@graph_scc_loop'(G, V, Q0, Q) :-
    term_arg0(1, Q0, Is),
    \+ avlt_search(Is, V, _), !,
    *portray_clause(user_error, loop_idx(V)),
    '@graph_scc'(G, V, Q0, Q),
    *portray_clause(user_error, loop_idx(done)).
'@graph_scc_loop'(_, V, Q0, Q) :-
    term_arg0(4, Q0, Cs),
    list_map(list_map(dif(V)), Cs), !,
    *portray_clause(user_error, loop_dif(V)),
    term_arg0(1, Q0, Is),
    avlt_search(Is, V, I0),
    '@graph_scc_stack'(I0, Q0, Q),
    *portray_clause(user_error, loop_dif(done)).
'@graph_scc_loop'(_, _, Q, Q).

'@graph_scc_stack'(I0, Q0, Q) :-
    term_arg0(3, Q0, [W|P]),
    term_arg0(1, Q0, Is),
    avlt_search(Is, W, I1),
    I0 @< I1, !,
    *portray_clause(user_error, stack(I0,I1)),
    term_rst0(3, Q0, Q1),
    term_arg0(3, Q1, P),
    '@graph_scc_stack'(I0, Q1, Q),
    *portray_clause(user_error, stack(done)).
'@graph_scc_stack'(_, Q, Q).

'@graph_scc_make'(V, s(I,Is,S0,[V|P],Cs), s(I,Is,S,P,[C|Cs])) :-
    '@graph_scc_maker'(V, s(S0,[]), s(S,C)).

'@graph_scc_maker'(V, s([V0|S0],C0), s(S,C)) :-
    if_(V=V0, S-C=S0-[V0|C0], '@graph_scc_maker'(V, s(S0,[V0|C0]), s(S,C))).

'@graph_scc_make'(V, [V0|S0], S, [V0|C]) :-
    if_(V=V0, S-C=S0-[], '@graph_scc_make'(V, S0, S, C)).

:- library("is").

tarjan(G, Vss) :-
    avlt_empty(Ls),
    avlt_empty(Is),
    avlt_empty(Vs),
    list_map(term_arg0(0), G, Vs0),
    list_foldl(scc_connect(G), Vs0, s(0,Is,Ls,Vs,[],[[]]), S),
    *portray_clause(user_error, S),
    term_arg0(5, S, [_|Vss]).

scc_connect(G, V, S0, S) :-
    *portray_clause(user_error, connect(V)),
    term_arg0(1, S0, Is),
    if_(avlt_member(Is, V), S = S0, '@scc_connect'(G, V, S0, S)),
    *portray_clause(user_error, connect(done)).

'@scc_connect'(G, V0, s(I0,Is0,Ls0,Vs0,Ws,Vss), S) :-
    *portray_clause(user_error, connecting(V0)),
    avlt_insert(V0, I0, Is0, Is1),
    avlt_insert(V0, I0, Ls0, Ls1),
    succ(I0, I),
    avlt_insert(V0, [], Vs0, Vs),
    list_element(G, V0-Ns),
    list_foldl(scc_neigh(G, V0), Ns, s(I,Is1,Ls1,Vs,[V0|Ws],Vss), S2),
    term_arg0(2, S2, Ls2),
    term_arg0(1, S2, Is2),
    avlt_search(Ls2, V0, L0),
    avlt_search(Is2, V0, J0),
    if_(L0=J0, scc_make(V0, S2, S), S = S2),
    *portray_clause(user_error, connecting(done)).

scc_neigh(G, V0, V1, S0, S) :-
    *portray_clause(user_error, neigh(V0,V1)),
    term_arg0(1, S0, Is),
    term_arg0(3, S0, Vs),
    if_(avlt_member(Is, V1),
        if_(avlt_member(Vs, V1), scc_stack(G, V0, V1, S0, S), S = S0),
        scc_undefined(G, V0, V1, S0, S)
    ),
    *portray_clause(user_error, neigh(done)).

scc_make(V, s(I,Is,Ls,Vs0,[W|Ws],[Us|Vss]), S) :-
    *portray_clause(user_error, make(V)),
    avlt_remove(W, [], Vs0, Vs),
    *portray_clause(user_error, V-[W|Ws]),
    S1 = s(I,Is,Ls,Vs,Ws,[[W|Us]|Vss]),
    if_(dif(V,W), scc_make(V, S1, S), S = s(I,Is,Ls,Vs,Ws,[[],[W|Us]|Vss])),
    *portray_clause(user_error, make(done)).

scc_undefined(G, V0, V1, S0, S) :-
    *portray_clause(user_error, undef(V0,V1)),
    scc_connect(G, V1, S0, S1),
    term_arg0(2, S1, Ls0),
    avlt_search(Ls0, V0, L0),
    avlt_search(Ls0, V1, L1),
    L is min(L0,L1),
    avlt_insert(V0, L, Ls0, Ls),
    term_rst0(2, S1, S),
    term_arg0(2, S, Ls),
    *portray_clause(user_error, undef(done)).

scc_stack(_, V0, V1, S0, S) :-
    *portray_clause(user_error, stack(V0,V1)),
    term_arg0(1, S0, Is0),
    term_arg0(2, S0, Ls0),
    avlt_search(Ls0, V0, L0),
    avlt_search(Is0, V1, I1),
    L is min(L0,I1),
    avlt_insert(V0, L, Ls0, Ls),
    term_rst0(2, S0, S),
    term_arg0(2, S, Ls),
    *portray_clause(user_error, stack(done)).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

edges(V-Vs, Cs0, Cs) :-
    term_from_chars(edge(V,Vs0), [], Cs0, Cs),
    '$uniques'(Vs0, Vs).
    % '$sort'(@<, Vs0, Vs).

complete(F, G) :-
    findall(V-[], '@complete'(F, V), G0, F),
    '$uniques'(G0, G).
    % '$sort'(@<, G0, G).

'@complete'(F, V) :-
    list_element(F, _-Vs),
    list_element(Vs, V),
    \+ list_element(F, V-_).

join(Cs0, Css, Cs) :-
    phrase(join(Cs0, Css), Cs).

join(_Cs0, []) --> [].
join(Cs0, [Cs|Css]) --> map(identity, Cs), map('@join'(Cs0), Css).

'@join'(Cs0, Cs) --> map(identity, Cs0), map(identity, Cs).

merge_name(Vss0, Vs) :-
    list_map(most(4), Vss0, Vss),
    list_map(join("\n"), Vss, Vs).

most(N, Vs0, Vs) :-
    list_length(Vs0, Vn0),
    Vn is min(N,Vn0),
    list_length(Vs, Vn),
    list_append(Vs, _, Vs0).

table0(V-Vs, T0, T) :-
    list_foldl(insert(V), Vs, T0, T).

table1(Vs, T0, T) :-
    list_foldl(insert(Vs), Vs, T0, T).

insert(V, K, T0, T) :-
    avlt_insert(K, V, T0, T).

vslabel(Es, KVs, ID) --> { list_element(KVs, ID-Vs) }, '@vslabel'(Es, Vs).

'@vslabel'(_, []) --> [].
'@vslabel'(Es, [V|Vs]) --> vlabel(Es, V), { most(3, Vs, Vs0) }, map('@vlabel'(Es), Vs0).

'@vlabel'(Es, V) --> "\\n", vlabel(Es, V).

vlabel(Es, ID) -->
    { list_nth0(ID, Es, E) },
    % { list_element(Es, v(ID,E)) },
    { number_chars(ID, Cs), '@portray_clause'(E, Cs0, []), list_append(Cs1, ".\n", Cs0) },
    map(identity, Cs1), " (", map(identity, Cs), ")".

:- flag(occurs_check, false).

test :-
    G = [
        0-[1],
        1-[2],
        2-[3,4],
        3-[0],
        4-[5],
        5-[6],
        6-[4,7],
        7-[]
    ],
    tarjan(G, Vss0),
    graph_scc(G, Vss),
    portray_clause(user_error, Vss0-Vss),
    false.

:- op(500, xfx, <>).

load :-
    phrase_from_file(map(identity, Cs0), [type(text)], "equations.pl"),
    phrase_from_file(map(identity, Cs1), [type(text)], "matrix.pl"),
    !,
    term_from_chars(Es, [], Cs0, "\n"),
    term_from_chars(M, [], Cs1, "\n"),
    % portray_clause(user_error, matrix(M)),
    findall(ID-E, list_nth0(ID, Es, E), Vs),
    list_length(Es, En),
    findall(ID0-IDs0, (list_element(Vs, ID0-_), findall(ID1, (list_element(Vs, ID1-_), 1 is (M>>(En*ID1)>>ID0)/\1), IDs0)), G),
    % avlt_empty(T0), list_foldl(table0, KVs, T0, T),
    phrase(dot(vlabel(Es), G), Cs),
    list_map(put_char(user_output), Cs),
    false.

next :-
    phrase_from_file(map(identity, Cs0), [type(text)], "graph4.pl"), !,
    term_from_chars(g(Es,G0), [], Cs0, "\n"),
    list_length(G0, Gn),
    tarjan(G0, Vss),
    graph_scc(G0, Vss),
    list_length(Vss, Cn),
    portray_clause(user_error, scc(Gn,Cn)),
    findall(N-Vs, list_nth0(N, Vss, Vs), KVs),
    avlt_empty(T0),
    % list_foldl(table1, Vss, T0, T),
    list_foldl(table0, KVs, T0, T),
    graph_map(avlt_search(T), G0, G1),
    graph_reduce(G1, G2),
    portray_clause(user_error, done),
    % list_map(avlt_search(T), [11,443], Vs0),
    % list_map(avlt_search(T), [33,284], Vs0),
    % list_map(avlt_search(T), [336], Vs0),
    % list_map(avlt_search(T), [2,3], Vs0),
    % list_map(avlt_search(T), [18,269], Vs0),
    % ancestors(Vs0, G2, G3), descendants(Vs0, G2, G4), graph_merge(G3, G4, G),
    G = G2,
    phrase(dot(vslabel(Es, KVs), G), Cs),
    list_map(put_char(user_output), Cs),
    false.

full :-
    phrase_from_file(map(identity, Cs0), [type(text)], "edges.pl"), !,
    list_foldl(edges, F, Cs0, "\n"), !,
    complete(F, G0),
    portray_clause(user_error, read),
    list_map(portray_clause(user_error), G0),
    % tarjan(G0, Vss),
    graph_scc(G0, Vss),
    list_length(Vss, Cn),
    portray_clause(user_error, scc(Cn)),
    % portray_clause(user_error, scc(beg)),
    % wall_time(inferences(tarjan(G0, Vss))),
    % portray_clause(user_error, scc(mid)),
    % wall_time(inferences(graph_scc(G0, Vss))),
    % portray_clause(user_error, scc(end)),
    % list_length(Vss, N), portray_clause(user_error, N-Vss),
    %% merge_name(Vss, Vs),
    % portray_clause(user_error, Vs),
    %% list_map(pair_key_value, KVs, Vs, Vss),
    avlt_empty(T0),
    %% list_foldl(table0, KVs, T0, T),
    list_foldl(table1, Vss, T0, T),
    avlt_length(T, Tn),
    list_length(G0, Gn),
    portray_clause(user_error, len(Tn,Gn)),
    graph_map(avlt_search(T), G0, G1),
    % G = G1,
    graph_reduce(G1, G),
    phrase(dot(vslabel, G), Cs),
    list_map(put_char(user_output), Cs).

plot :-
    phrase_from_file(map(identity, Cs0), [type(text)], "edges.pl"), !,
    list_foldl(edges, F, Cs0, "\n"), !,
    complete(F, G0),
    phrase(single_vertices(G0), Vs0), phrase(map(keep_0, Vs0), Vs1),
    list_foldl(without_vertex, Vs1, G0, G1),
    graph_transposed(G1, G2),
    phrase(single_vertices(G2), Vs2), phrase(map(keep_0, Vs2), Vs3),
    list_foldl(without_vertex, Vs3, G2, G3),
    graph_transposed(G3, G4),
    G = G4,
    phrase(dot(G), Cs),
    list_map(put_char(user_output), Cs).
% RUST_LOG=warn ordines -t halt plot -g plot | sed -e 's/\\/\\\\/g' > /tmp/digraph.gv; cat /tmp/digraph.gv | dot -Tsvg > /tmp/digraph.svg

% cat graph.gv | dot -Kneato -Goverlap=prism -Tsvg > graph.svg
