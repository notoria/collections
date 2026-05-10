:- op(950, fx, *). *(_). goal_expansion(*_, true).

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
'@graph_scc_loop'(_G, V, Q0, Q) :-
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

scc_stack(_G, V0, V1, S0, S) :-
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

