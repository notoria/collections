:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(lists)).
:- use_module(library(format)).

n_magic(N, Ms, A, B, C, D) :-
    length(Ms, N),
    maplist(same_length(Ms), Ms),
    N2 #= N * N,
    term_variables(Ms, Vs), Vs ins 1..N2,
    all_distinct(Vs),
    lines_sum(Ms, A),
    transpose(Ms, Ts),
    lines_sum(Ts, B),
    diagonal1_sum(Ms, C),
    diagonal2_sum(Ms, D),
    Ms = [Xs|_],
    chain(#<, Xs),
    Ts = [Ys|_],
    chain(#<, Ys),
    true.

sum([S], S).
sum([L|Ls], S) :-
    S1 #= S - L,
    sum(Ls, S1).

lines_sum([], _).
lines_sum([L|Ls], S) :-
    sum(L, S),
    lines_sum(Ls, S).

diagonal1_sum(Lss, S) :-
    length(Lss, N),
    N1 #= N - 1,
    diagonal1_sum_(Lss, N1, S).

diagonal1_sum_(Lss, 0, S) :-
    nth0(0, Lss, Ls),
    nth0(0, Ls, S),
    !.

diagonal1_sum_(Lss, N, S) :-
    nth0(N, Lss, Ls),
    nth0(N, Ls, L),
    S1 #= S - L,
    N1 #= N - 1,
    diagonal1_sum_(Lss, N1, S1).

diagonal2_sum(Lss, S) :-
    length(Lss, N),
    N1 #= N - 1,
    diagonal2_sum_(Lss, 0, N1, S).

diagonal2_sum_(Lss, M, 0, S) :-
    nth0(M, Lss, Ls),
    nth0(0, Ls, S).

diagonal2_sum_(Lss, M, N, S) :-
    nth0(M, Lss, Ls),
    nth0(N, Ls, L),
    S1 #= S - L,
    N1 #= N - 1,
    M1 #= M + 1,
    diagonal2_sum_(Lss, M1, N1, S1).
