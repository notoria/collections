:- library("avlt").
:- library("fold").
:- library("reif").
:- library("is").

% CVs: s(C,V,Vs) -> []
% VVss: V -> C-Vs
'@dijkstra2'(>, _, _, _, VVss-CVs, VVss-CVs).
'@dijkstra2'(=, Vs, V, C, VVss0-CVs0, VVss-CVs) :-
    avlt_search(VVss0, V, C-Vss0),
    list_append(Vss0, [Vs], Vss),
    avlt_insert(V, C-Vss, VVss0, VVss),
    avlt_insert(C-Vs, [], CVs0, CVs).
'@dijkstra2'(<, Vs, V, C, VVss0-CVs0, VVss-CVs) :-
    avlt_insert(V, C-[Vs], VVss0, VVss),
    avlt_insert(C-Vs, [], CVs0, CVs).

'@dijkstra1'(C0, Vs0, V1-C1, VVss0-CVs0, VVss-CVs) :-
    '$integer_add'(C0, C1, C2), % C2 is C0+C1,
    list_append(Vs0, [V1], Vs1),
    if_(avlt_member(VVss0, V1), avlt_search(VVss0, V1, C3-_), succ(C2, C3)),
    term_compare(O, C2, C3),
    '@dijkstra2'(O, Vs1, V1, C2, VVss0-CVs0, VVss-CVs).

'@dijkstra0'(VVss0-CVs0, VVss-CVs) :-
    avlt_remove_minimum(C0-Vs0, [], CVs0, CVs1),
    list_last(Vs0, V0),
    findall(V1-C1, link(_, C1, _, V0, V1), VVss1),
    list_foldl('@dijkstra1'(C0, Vs0), VVss1, VVss0-CVs1, VVss-CVs).

'@dijksta0'(C0, CVs, Vss, Vss) :-
    avlt_minimum(CVs, C-_, _),
    C0 @< C.

dijkstra0(C-Vss, V0, V) :-
    Vs0 = [V0],
    avlt_empty(VVss0), avlt_insert(V0, 0-[Vs0], VVss0, VVss1),
    avlt_empty(CVs0), avlt_insert(0-Vs0, [], CVs0, CVs1),
    foldl('@dijkstra0', VVss1-CVs1, VVss-CVs),
    avlt_search(VVss, V, C1-Vss1),
    if_(avlt_empty(CVs), Vss2 = Vss1, '@dijksta0'(C1, CVs, Vss1, Vss2)),
    !,
    C-Vss = C1-Vss2.

% CVss = C-[Vs|Vss]
dijkstra(V0, VVsss) :-
    Vs0 = [V0],
    avlt_empty(VVss0), avlt_insert(V0, 0-[Vs0], VVss0, VVss1),
    avlt_empty(CVs0), avlt_insert(0-Vs0, [], CVs0, CVs1),
    foldl('@dijkstra0', VVss1-CVs1, VVss-CVs0),
    % avlt_minimum(CVs, C-Vs, []), list_last(Vs, V),
    % avlt_search(VVss, V, CVss).
    VVsss = VVss.
