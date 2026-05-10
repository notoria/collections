:- library("list").

interpreter(Is, S) :-
    list_foldl(interpret, Is, 0, S).

interpret(I, S0, S) :-
    '@to_zero'(S0, S1),
    '@interpret'(I, S1, S).

'@to_zero'(S0, S) :-
    nonvariable(S0),
    list_map(\==(S0), [-1,256]), !,
    S = S0.
'@to_zero'(S, S) :-
    dif(S, -1),
    dif(S, 256).
'@to_zero'(-1, 0).
'@to_zero'(256, 0).

'@interpret'(i, S0, S) :-
    '$integer_add'(1, S0, S).
'@interpret'(d, S0, S) :-
    '$integer_add'(1, S, S0).
'@interpret'(s, S0, S) :-
    '$integer_mul'(S0, S0, S).
'@interpret'(o, S, S) :-
    number_chars(S, Cs),
    stream_property(So, alias(user_output)),
    list_map('$stream_put'(char, So), Cs),
    '$stream_put'(char, So, '\n'),
    '$stream_flush'(So).
    % list_map('$write_atomic'(user_output), [S,'\n']).

edge(S0, S) :-
    list_element("ids", I),
    interpret(I, S0, S),
    integer_between(0, 255, S).

link(_, 1, _, S0, S) :-
    edge(S0, S).

:- include("dijkstra").

% dijkstra(X, Xs) :-
%     '@dijkstra'([0-[X]], [], Xs).
% 
% '@dijkstra'([], Visited, Visited).
% '@dijkstra'([N0-Vs0|Unvisited0], Visited0, Visited) :-
%     minimum(N0-Vs0, Visited0), !,
%     succ(N0, N),
%     [V0|_] = Vs0,
%     findall(N-[V|Vs0], edge(V0, V), Unvisited1),
%     list_append(Unvisited0, Unvisited1, Unvisited2),
%     list_sorted(@<, Unvisited2, Unvisited),
%     '@dijkstra'(Unvisited, [N0-Vs0|Visited0], Visited).
% '@dijkstra'([_|Unvisited], Visited0, Visited) :-
%     '@dijkstra'(Unvisited, Visited0, Visited).
% 
% minimum(N-[X|_], Xs0) :-
%     list_element(Xs0, N0-[X|_]),
%     N0 @> N.
% minimum(N-[V|_], Xs0) :-
%     \+ list_element(Xs0, _-[V|_]).

:- library("format").

test :-
    dijkstra(0, Xs0),
    avlt_list(  in, lr, entry, Xs0, Xs),
    list_map(portray_clause(user_output), Xs),
    % list_sorted(@<, Xs0, Xs),
    % list_element(Xs, X),
    % portray_clause(user_output, X),
    false.
