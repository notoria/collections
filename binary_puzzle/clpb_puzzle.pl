:- use_module(library(debug)).
:- use_module(library(clpb)).
:- use_module(library(clpz)).
:- use_module(library(dif)).
:- use_module(library(lists)).

puzzle(Bs) :-
    length(Bs, N0),
    N #= N0 // 2,
    maplist(same_length(Bs), Bs),
    term_variables(Bs, Vs),
    Vs ins 0..1,
    transpose(Bs, Ts),
    all_dif(Bs),
    all_dif(Ts),
    maplist(sum(N), Bs),
    maplist(sum(N), Ts),
    bagof(Ws, Xs^(member(Xs, Bs), windows(3, Xs, Ws)), Wss),
    *maplist(dist, Wss),
    bagof(Ws, Xs^(member(Xs, Ts), windows(3, Xs, Ws)), TWss),
    *maplist(dist, TWss).

all_dif([]).
all_dif([D|Ds]) :-
    maplist(dif(D), Ds),
    all_dif(Ds).

sum(S, Ns) :-
    sum(Ns, 0, S).

sum([], S, S).
sum([N|Ns], S0, S) :-
    S1 #= S0 + N,
    sum(Ns, S1, S).

windows(N, Ls, Ws) :-
    length(Ws, N),
    append(Ts, _, Ls),
    append(_, Ws, Ts).

dist([A, B, C]) :-
    sat(+([A, B, C]) * +([~A, ~B, ~C])).

:- use_module(library(format)).

one(N) :-
    length(Bs, N),
    *Bs = [[1,1,0,0],[1,0,1,0],[0,1,0,1],[0,0,1,1]],
    puzzle(Bs),
    write(ok), nl,
    term_variables(Bs, Vs),
    labeling(Vs),
    maplist(portray_clause, Bs),
    write('Solution.'), nl.


