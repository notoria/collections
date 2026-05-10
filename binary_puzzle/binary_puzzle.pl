:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dif)).
:- use_module(library(lists)).

puzzle(Board) :-
    length(Board, _),
    maplist(same_length(Board), Board),
    term_variables(Board, Vs),
    Vs ins -1\/1,
    transpose(Board, TBoard),
    all_dif(Board),
    all_dif(TBoard),
    maplist(sum(0), Board),
    maplist(sum(0), TBoard),
    bagof(Ws, Bs^(member(Bs, Board), windows(3, Bs, Ws)), Wss),
    maplist(dist, Wss),
    bagof(Ws, Bs^(member(Bs, TBoard), windows(3, Bs, Ws)), TWss),
    maplist(dist, TWss).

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

% dist([]).
% dist([_]).
% dist([_, _]).
dist([A, B, C]) :-
    (A #\= B #\/ A #\= C #\/ B #\= C).

:- use_module(library(format)).

zero(-1, 0) :- !.
zero(Z, Z).

print(Clause) :-
    portray_clause(Clause),
    write(solution), nl.

one(N) :-
    length(Bs, N),
    puzzle(Bs),
    term_variables(Bs, Vs),
    labeling([ff], Vs),
    maplist(maplist(zero), Bs, Ps),
    maplist(portray_clause, Ps),
    write('Solution.'), nl.

run(N) :-
    bagof(
        Bs,
        Vs^(
            length(Bs, N),
            puzzle(Bs),
            term_variables(Bs, Vs),
            labeling([ff], Vs)
        ),
        Bss0
    ),
    length(Bss0, N0),
    setof(Bs, member(Bs, Bss0), Bss),
    length(Bss, N),
    format("~d ~d\n", [N0, N]),
    maplist(maplist(maplist(zero)), Bss, Pss),
    maplist(maplist(print), Pss).
