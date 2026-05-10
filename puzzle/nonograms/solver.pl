:- module(nonogram, []).

:- use_module(library(lists)).

nonogram_naive(Xss, Yss, YBoard) :-
    maplist(line, Yss, YBoard),
    transpose(YBoard, XBoard),
    maplist(line, Xss, XBoard).

line(Ns, Line) :-
    maplist(length, Lss, Ns),
    maplist(maplist(=(1)), Lss),
    line_(Lss, Mss, Zss),
    append(Mss, Line),
    maplist(maplist(=(0)), Zss).

line_([Ls|Lss], [Zs|Mss], [Zs|Zss]) :-
    line_(Lss, Ls, Mss, Zss).

line_([], Ls, [Ls,Zs], [Zs]).
line_([Ls|Lss], Ls0, [Ls0,Zs|Mss], [Zs|Zss]) :-
    Zs = [_|_],
    line_(Lss, Ls, Mss, Zss).


nonogram(Xss, Yss, YBoard) :-
    transpose(YBoard, XBoard),
    % maplist(all, Xss, Yss, XBoard, YBoard).
    % maplist(maplist(all(Xss, XBoard)), Yss, YBoard).
    all(Xss, XBoard, Yss, YBoard).

all([], [], Yss, Lss) :-
    maplist(line, Yss, Lss).
all([Xs|Xss], [Ms|Mss], Yss, Lss) :-
    line(Xs, Ms),
    all(Yss, Lss, Xss, Mss).

:- use_module(library(format)).
:- use_module(library(time)).
test :-
    Solution = [
        [0,0,0,1,1,0,0,0],
        [0,0,0,0,1,0,0,0],
        [1,1,1,1,1,1,0,0],
        [1,0,1,1,1,1,1,0],
        [0,0,1,1,1,1,1,1],
        [0,0,1,1,0,0,1,1],
        [0,1,1,1,0,0,1,1],
        [1,1,0,1,0,0,0,0],
        [0,1,1,1,0,0,0,0]
    ],
    length(Ls, 8),
    length(B, 9),
    maplist(same_length(Ls), B),
    Xss = [[2,1],[1,3],[5,1],[1,7],[5],[3],[4],[3]],
    length(Xss, 8),
    Yss = [[2],[1],[6],[1,5],[6],[2,2],[3,2],[2,1],[3]],
    length(Yss, 9),
    writeq(fast), nl,
    time(nonogram(Xss, Yss, B)),
    writeq(slow), nl,
    time(nonogram_naive(Xss, Yss, B)),
    writeq(done), nl,
    (B == Solution -> true ; writeq(failed), nl),
    maplist(portray_clause, B), nl,
    false.
