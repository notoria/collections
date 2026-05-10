:- library("dcg").

walk(G, V, V) --> [V], { element(G, V-_) }.
% walk(G, V0, V) --> [V0], { element(G, W-Vs), W == V0, !, element(Vs, V1) }, walk(G, V1, V).
walk(G, V0, V) -->
    [V0],
    { element(G, V0-Vs), element(Vs, V1) },
    walk(G, V1, V).

path(G, V0, V) --> path_(G, [V0], V0, V).

path_(G, Vs, V, V) --> [V], { element(G, V-_) }.
path_(G, Vs, V0, V) -->
    [V0],
    { element(G, V0-Vs0), element(Vs0, V1), \+ element(Vs, V1) },
    path_(G, [V1|Vs], V1, V).

% G = [V-Vs|VVs].
dijkstra(G, _, _) :-
    \+ ground(G), !,
    throw(error(instantiation_error,dijkstra/4)).
% dijkstra(G, V0, V, [V0|Path]) :-
dijkstra(G, V0, Vs) :-
    element(G, V0-_),
    foldl(dijkstra_(G), _, s([0-[V0]],[]), s([],Vs)).

% dijkstra_(G, _, S, _) :-
%     s(Us,Vs) = S,
%     writeq(state), nl,
%     writeq(Us), nl,
%     writeq(Vs), nl,
%     false.
dijkstra_(G, _, s(Us0,Vs), s(Us,Vs)) :-
    select(E, Us0, Us),
    element([Us,Vs], Ws),
    element(Ws, E), !.
dijkstra_(G, _, s(Us0,Vs), s(Us,Vs)) :-
    select(N0-[X|_], Us0, Us),
    element([Us,Vs], Ws),
    element(Ws, N-[X|_]),
    N0 @> N, !.
dijkstra_(G, _, s(Us0,Vs), s(Us,[N0-Xs0|Vs])) :-
    select(N0-Xs0, Us0, Us1),
    \+ (element(Us1, N-_), N0 @> N), !,
    succ(N0, N),
    [X0|_] = Xs0,
    findall(
        N-[X|Xs0],
        (element(G, X0-Xs), element(Xs, X), \+ element(Xs0, X)),
        Us,
        Us1
    ).
% dijkstra_(G, _, s([N0-[X|_]|Us],Vs), s(Us,Vs)) :-
%     element([Us,Vs], Ws),
%     element(Ws, N-[X|_]),
%     N0 @> N, !.

:- include("/tmp/borders").

borders(G) :-
    findall(
        V-Vs,
        (   (borders(V, _) ; borders(_, V)),
            V \= none,
            findall(W, ((borders(V, W) ; borders(W, V)), V \= none), Vs)
        ),
        G0
    ),
    sort(G0, G).

paths(V0, Vs) :-
    borders(G),
    dijkstra(G, V0, Vs).
