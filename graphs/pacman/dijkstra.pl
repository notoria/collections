:- library("avlt").
:- library("fold").
:- library("reif").
:- library("is").

% CVs: s(C,V,Vs) -> []
% VCs: V -> C-Vs
'@dijkstra2'(>, _, _, _, VCs-CVs, VCs-CVs).
'@dijkstra2'(=, Vs, V, C, VCs0-CVs0, VCs-CVs) :-
    avlt_search(VCs0, V, C-Vss0),
    list_append(Vss0, [Vs], Vss),
    avlt_insert(V, C-Vss, VCs0, VCs),
    avlt_insert(C-Vs, [], CVs0, CVs).
'@dijkstra2'(<, Vs, V, C, VCs0-CVs0, VCs-CVs) :-
    avlt_insert(V, C-[Vs], VCs0, VCs),
    avlt_insert(C-Vs, [], CVs0, CVs).

'@dijkstra1'(C0, Vs0, V1-C1, VCs0-CVs0, VCs-CVs) :-
    '$integer_add'(C0, C1, C2), % C2 is C0+C1,
    list_append(Vs0, [V1], Vs1),
    if_(avlt_member(VCs0, V1), avlt_search(VCs0, V1, C3-_), succ(C2, C3)),
    term_compare(O, C2, C3),
    '@dijkstra2'(O, Vs1, V1, C2, VCs0-CVs0, VCs-CVs).

'@dijkstra0'(VCs0-CVs0, VCs-CVs) :-
    avlt_remove_minimum(C0-Vs0, [], CVs0, CVs1),
    list_last(Vs0, V0),
    findall(V1-C1, link(_, C1, _, V0, V1), VCs1),
    list_foldl('@dijkstra1'(C0, Vs0), VCs1, VCs0-CVs1, VCs-CVs).

dijkstra0(C-Vs, V0, V) :-
    Vs0 = [V0],
    avlt_empty(VCs0), avlt_insert(V0, 0-[Vs0], VCs0, VCs1),
    avlt_empty(CVs0), avlt_insert(0-Vs0, [], CVs0, CVs1),
    foldl('@dijkstra0', VCs1-CVs1, VCs-CVs),
    avlt_search(VCs, V, C1-Vs1),
    avlt_minimum(CVs, C2-_, _),
    C1 @< C2, !,
    C-Vs = C1-Vs1.

% CVss = C-[Vs|Vss]
dijkstra(V0, VCss) :-
    Vs0 = [V0],
    avlt_empty(VCs0), avlt_insert(V0, 0-[Vs0], VCs0, VCs1),
    avlt_empty(CVs0), avlt_insert(0-Vs0, [], CVs0, CVs1),
    foldl('@dijkstra0', VCs1-CVs1, VCs-CVs0),
    % avlt_minimum(CVs, C-Vs, []), list_last(Vs, V),
    % avlt_search(VCs, V, CVss).
    VCss = VCs.
