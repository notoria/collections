:- library("avlt").
:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- library("fold").
:- include("tools").
:- flag(occurs_check, false).
:- include("/tmp/inferences").
:- include("/tmp/wall_time").

split(C, Cs, Css) :-
    phrase(map(split(C), Css), Cs).

number_from_chars(Cs, N) :-
    number_chars(N, Cs).

cluster(L, Vs, Cs) :-
    avlt_empty(Cs0),
    '@cluster'(L, Vs, Cs0-0, Cs-_).

'@cluster'(_, [], Cs, Cs).
'@cluster'(L, [V|Vs], Cs0, Cs) :-
    list_foldl('@cluster'(L, V), Vs, Cs0, Cs1),
    '@cluster'(L, Vs, Cs1, Cs).

'@cluster'(L, Xs0, Xs1, Cs0-Cn0, Cs-Cn) :-
    Ds = [_,_,_],
    % list_equisized(Xs0, Ds),
    list_map('$integer_add', Ds, Xs0, Xs1),
    list_map('$integer_mul', Ds, Ds, Ps),
    list_foldl('$integer_add', Ps, 0, S),
    avlt_insert(k(S,Xs0,Xs1), [], Cs0, Cs1),
    term_compare(O, L, Cn0),
    '@cluster'(O, Cn0, Cs1, Cn, Cs).

'@cluster'(>, Cn0, Cs, Cn, Cs) :-
    '$integer_add'(1, Cn0, Cn).
'@cluster'(=, Cn, Cs1, Cn, Cs) :-
    avlt_remove_maximum(_, _, Cs1, Cs).


cluster1(Vs, Cs) :-
    avlt_empty(Cs0),
    '@cluster10'(Vs, Cs0-0, Cs-_).

'@cluster10'([], Cs, Cs).
'@cluster10'([V|Vs], Cs0, Cs) :-
    list_foldl('@cluster11'(V), Vs, Cs0, Cs1),
    '@cluster10'(Vs, Cs1, Cs).

'@cluster11'(Xs0, Xs1, Cs0-Cn0, Cs-Cn) :-
    Ds = [_,_,_],
    % list_equisized(Xs0, Ds),
    list_map('$integer_add', Ds, Xs0, Xs1),
    list_map('$integer_mul', Ds, Ds, Ps),
    list_foldl('$integer_add', Ps, 0, S),
    avlt_insert(k(S,Xs0,Xs1), [], Cs0, Cs1),
    term_compare(O, 1000, Cn0),
    '@cluster11'(O, Cn0, Cs1, Cn, Cs).

'@cluster11'(>, Cn0, Cs, Cn, Cs) :-
    '$integer_add'(1, Cn0, Cn).
'@cluster11'(=, Cn, Cs1, Cn, Cs) :-
    avlt_remove_maximum(_, _, Cs1, Cs).

% graph_vertex(+, V0, G0, G).
% graph_vertex(-, V0, G0, G).
% graph_edge(+, V0-V1, G0, G).
% graph_edge(-, V0-V1, G0, G).

graph_from_key(k(_,V0,V1), G0, G) :-
    if_(avlt_member(G0, V0), avlt_search(G0, V0, Vs0), avlt_empty(Vs0)),
    avlt_insert(V1, [], Vs0, Ws0), avlt_insert(V0, Ws0, G0, G1),
    if_(avlt_member(G1, V1), avlt_search(G1, V1, Vs1), avlt_empty(Vs1)),
    avlt_insert(V0, [], Vs1, Ws1), avlt_insert(V1, Ws1, G1, G).

graph(G0, G) :-
    avlt_list(in, lr, entry, G0, VVs0),
    list_map('@graph', VVs0, G).

'@graph'(V-Vs0, V-Vs) :-
    avlt_list(in, lr, key, Vs0, Vs).

:- include("scc").

part1 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/08"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/08"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(split(','), Ls0, Css0),
    list_map(list_map(number_from_chars), Css0, Vs),
    % list_map(portray_clause(user_error), Vs),
    cluster1(Vs, Ks0),
    avlt_list(in, lr, key, Ks0, Ks),
    avlt_empty(G0), list_foldl(graph_from_key, Ks, G0, G1), graph(G1, G),
    once(tarjan(G, SCC0)),
    once(graph_scc(G, SCC1)),
    SCC0 == SCC1,
    % portray_clause(user_error, G),
    list_map(list_length, SCC0, Ns0),
    portray_clause(user_error, Ns0),
    list_sorted(@>=, Ns0, [N0,N1,N2|_]),
    N is N0*N1*N2,
    portray_clause(user_output, N),
    false.

cluster2([]) --> [].
cluster2([V|Vs]) -->
    map('@cluster2'(V), Vs),
    cluster2(Vs).

'@cluster2'(Xs0, Xs1) -->
    {   Ds = [_,_,_],
        % list_equisized(Xs0, Ds),
        list_map('$integer_add', Ds, Xs0, Xs1),
        list_map('$integer_mul', Ds, Ds, Ps),
        list_foldl('$integer_add', Ps, 0, S)
    },
    [k(S,Xs0,Xs1)].

cluster2(Vs, N) :-
    list_length(Vs, Vn),
    wall_time(inferences(phrase(cluster2(Vs), Cs0))),
    list_sorted(@=<, Cs0, Cs1),
    % wall_time(inferences('@cluster2'(Vn, Cs1, Cs))),
    avlt_empty(T0), phrase(foldl('@cluster2'(Vn), Cs1, s(next,T0), _), Cs2),
    list_append(Cs2, Cs3, Cs1),
    list_append(Cs4, _, Cs3),
    list_append(Cs2, Cs4, Cs5),
    avlt_empty(G0), list_foldl(graph_from_key, Cs5, G0, G1), graph(G1, G),
    tarjan(G, [_]), !,
    list_reversed(Cs5, Cs),
    % list_length(Cs, Cn), portray_clause(user_error, Cs-Cn),
    [k(_,[X|_],[Y|_])|_] = Cs,
    N is X*Y.

'@cluster2'(Vn, K, S0, S) -->
    { term_arg0(0, S0, A) },
    '@cluster2'(A, Vn, K, S0, S).

% '@cluster2'(A, _, _, S0, _) -->
%     { portray_clause(user_error, A), false }.
'@cluster2'(stop, _, _, s(stop,Cs), s(stop,Cs)) --> [].
'@cluster2'(next, Vn, k(S,V0,V1), s(next,Cs0), s(Q,Cs)) -->
    [k(S,V0,V1)],
    {   avlt_insert(V0, [], Cs0, Cs1),
        avlt_insert(V1, [], Cs1, Cs),
        avlt_length(Cs, Cn),
        term_compare(O, Vn, Cn),
        '@cluster2'(O, Q)
    }.

'@cluster2'(>, next).
'@cluster2'(=, stop).

% '@cluster2'(Vn, [_|Cs0], Cs) :-
%     avlt_empty(G0), list_foldl(graph_from_key, Cs0, G0, G1), graph(G1, G),
%     list_length(G, Vn),
%     tarjan(G, [_]),
%     % tarjan(G, SCC),
%     % list_length(G, Gn),
%     % list_length(SCC, Sn),
%     % portray_clause(user_error, Gn-Sn),
%     % SCC = [_], Gn = Vn,
%     !,
%     '@cluster2'(Vn, Cs0, Cs).
% '@cluster2'(_, Cs, Cs).

'@cluster20'([], Cs, Cs).
'@cluster20'([V|Vs], Cs0, Cs) :-
    list_foldl('@cluster21'(V), Vs, Cs0, Cs1),
    '@cluster20'(Vs, Cs1, Cs).

'@cluster21'(Xs0, Xs1, Cs0, Cs) :-
    Ds = [_,_,_],
    % list_equisized(Xs0, Ds),
    list_map('$integer_add', Ds, Xs0, Xs1),
    list_map('$integer_mul', Ds, Ds, Ps),
    list_foldl('$integer_add', Ps, 0, S),
    avlt_insert(k(S,Xs0,Xs1), [], Cs0, Cs).

'@cluster22'(Ks0, Ks) :-
    avlt_remove_maximum(_, _, Ks0, Ks1),
    avlt_list(in, lr, key, Ks1, Cs),
    avlt_empty(G0), list_foldl(graph_from_key, Cs, G0, G1), graph(G1, G),
    tarjan(G, SCC),
    list_length(SCC, N),
    if_(dif(N,1), (portray_clause(user_error, Cs), false), true),
    !,
    '@cluster22'(Ks1, Ks).
'@cluster22'(Ks, Ks).

k(Vs, Cs) :-
    list_length(Vs, Vn),
    avlt_empty(Cs0),
    wall_time(inferences('@k0'(Vn, Vs, Cs0, Cs1))),
    wall_time(inferences('@k1'(Vn, Cs1, Cs))).

'@k0'(_, [], Cs, Cs).
'@k0'(Vn, [V|Vs], Cs0, Cs) :-
    list_foldl('@k'(Vn, V), Vs, Cs0, Cs1),
    '@k0'(Vn, Vs, Cs1, Cs).

'@k'(Vn, V0, V1, Cs0, Cs) :-
    Ds = [_,_,_],
    list_map('$integer_add', Ds, V0, V1),
    list_map('$integer_mul', Ds, Ds, Ps),
    list_foldl('$integer_add', Ps, 0, S),
    avlt_insert(k(S,V0,V1), [], Cs0, Cs1),
    once('@k1'(Vn, Cs1, Cs)).

'@k1'(Vn, Cs0, Cs) :-
    % avlt_list(in, lr, key, Cs0, Ks0), \+ list_append(_, [k(S,_,_),k(S,_,_)|_], Ks0),
        avlt_remove_maximum(_, _, Cs0, Cs1),
        avlt_list(in, lr, key, Cs1, Ks),
        avlt_empty(G0), list_foldl(graph_from_key, Ks, G0, G1), graph(G1, G),
    list_length(G, Vn),
    tarjan(G, [_]),
    % list_length(G, Gn),
    % once(tarjan(G, SCC)),
    % list_length(SCC, Sn),
    % % portray_clause(user_error, Gn-Sn),
    % SCC = [_], Gn = Vn,
    !,
    '@k1'(Vn, Cs1, Cs).
'@k1'(_, Cs, Cs).

part2 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/08"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/08"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(split(','), Ls0, Css0),
    list_map(list_map(number_from_chars), Css0, Vs), !,
    % cluster2(Vs, _),
    cluster2(Vs, Ks0),
    portray_clause(user_output, Ks0),
    false,
    k(Vs, Ks0),
        % L0 is Vn-1,
        % % list_map(portray_clause(user_error), Vs),
        % foldl(succ, L0, L),
        % portray_clause(user_error, limit(L)),
        % cluster(L, Vs, Ks0),
        % avlt_list(in, lr, key, Ks0, Ks),
        % avlt_empty(G0), list_foldl(graph_from_key, Ks, G0, G1), graph(G1, G),
        % list_length(G, Vn),
        % tarjan(G, [_]), !,
        % % avlt_length(Ks0, Kn),
        % % avlt_maximum(Ks0, k(_,V0,V1), []),
    avlt_list(in, rl, key, Ks0, Ks), list_length(Ks, Kn), portray_clause(user_error, Ks-Kn),
    avlt_maximum(Ks0, k(_,[X0|_],[Y0|_]), []),
    '$integer_mul'(X0, Y0, N),
    % portray_clause(user_error, [V0,V1]-[Kn,X0,Y0,N]),
    portray_clause(user_output, N),
    false.
