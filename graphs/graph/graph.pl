:- library("avlt").
:- library("list").
:- library("dcg").


% map(_G__1, []) --> [].
% map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).


walk(G, Vs, V0, V) :-
    walk_length(Vs, Es),
    phrase(foldl('@walk'(G), Es, V0, V), Es),
    % phrase(foldl('@place', Es, V0, V), [V0|Vs]).
    phrase('@place0'(Es), Vs).

walk_length([], []).
walk_length([V|Vs], [_|Es]) :-
    list_length([V|Vs], Es).

'@place0'([]) --> [].
'@place0'([V0-V1|Es]) --> [V0], foldl('@place1', [V0-V1|Es], V0, _).

'@place1'(V0-V1, V0, V1) --> [V1].

'@place'(V0-V1, V0, V1) --> [V1].

'@walk'(G, _, V0, V) -->
    [V0-V1], { list_element(G, V0-Vs), list_element(Vs, V1) }.

test_walk(Vs, V0, V) :-
    borders(G),
    walk(G, Vs, V0, V).

% walk(G, V, V) --> [V], { list_element(G, V-_) }.
% % walk(G, V0, V) --> [V0], { list_element(G, W-Vs), W == V0, !, list_element(Vs, V1) }, walk(G, V1, V).
% walk(G, V0, V) -->
%     [V0],
%     { list_element(G, V0-Vs), list_element(Vs, V1) },
%     walk(G, V1, V).

path(G, V0, V) --> { avlt_empty(Us) }, '@path'(G, Us, V0, V).

'@path'(G, Us0, V, V) --> [V], { list_element(G, V-_) }.
'@path'(G, Us0, V0, V) -->
    [V0],
    {   list_element(G, V0-Vs0),
        list_element(Vs0, V1),
        \+ avlt_search(Us0, V1, _),
        avlt_insert(V1, [], Us0, Us)
    },
    '@path'(G, Us, V1, V).

'@path_first'([]) --> [].
'@path_first'([V-_|_]) --> [V].

'@path_last'([]) --> [].
'@path_last'([_-V|_]) --> [V].

path(G, Vs, V0, V) :-
    avlt_empty(Vs0), phrase('@path'(G, Vs0, V0, V), Es),
    phrase(('@path_first'(Es), '@path_last'(Es)), Vs).

insert(E, T0, T) :-
    avlt_insert(E, [], T0, T).

% '@dijkstra'(G, _, S, _) :-
%     s(Us0,Vs0) = S,
%     avlt_list(in, lr, key, Us0, Us),
%     avlt_list(in, lr, key, Vs0, Vs),
%     writeq(state), nl,
%     writeq(Us), nl,
%     writeq(Vs), nl,
%     false.
'@dijkstra'(G, _, s(Us0,Vs), s(Us,Vs)) :-
    avlt_remove_minimum(N0-[X|_], [], Us0, Us),
    avlt_element(Vs, N-[X|_], _),
    N0 @> N, !.
'@dijkstra'(G, _, s(Us0,Vs0), s(Us,Vs)) :-
    avlt_remove_minimum(N0-Xs0, [], Us0, Us1),
    avlt_insert(N0-Xs0, [], Vs0, Vs),
    succ(N0, N),
    [X0|_] = Xs0,
    findall(
        N-[X|Xs0],
        (list_element(G, X0-Xs), list_element(Xs, X), \+ list_element(Xs0, X)),
        Vss
    ),
    list_foldl(insert, Vss, Us1, Us).

% G = [V-Vs|VVs].
dijkstra(G, _, _) :-
    \+ ground(G), !,
    throw(error(instantiation_error,dijkstra/4)).
% dijkstra(G, V0, V, [V0|Path]) :-
dijkstra(G, V0, Path) :-
    list_element(G, V0-_),
    list_map(avlt_empty, [Us0,Vs0]),
    insert(0-[V0], Us0, Us),
    list_foldl('@dijkstra'(G), _, s(Us,Vs0), s(Us0,Vs)),
    avlt_list(in, lr, key, Vs, Path).

:- include("borders").

'@border'(V0, V1) :-
    borders(V0, V1),
    V1 \= none.
'@border'(V0, V1) :-
    borders(V1, V0),
    V0 \= none.

'@borders'(V0, Vs) :-
    '@border'(V0, _),
    findall(V, '@border'(V0, V), Vs).

% borders(G) :-
%     findall(
%         V-Vs,
%         (   (borders(V, _) ; borders(_, V)),
%             V \= none,
%             findall(W, ((borders(V, W) ; borders(W, V)), W \= none), Vs)
%         ),
%         G0
%     ),
%     list_sorted(@=<, G0, G).
borders(G) :-
    findall(V-Vs, '@borders'(V, Vs), G0),
    list_sorted(@=<, G0, G).

paths(V0, Vs) :-
    borders(G),
    dijkstra(G, V0, Vs).
