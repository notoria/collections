:- library("list").

nonogram_naive(Xss, Yss, YBoard) :-
    list_map(line, Yss, YBoard),
    list_transpose(YBoard, XBoard),
    list_map(line, Xss, XBoard).

line(Ns, Line) :-
    list_map(list_length, Lss, Ns),
    list_map(list_map(=(1)), Lss),
    '@line'(Lss, Mss, Zss),
    list_append(Mss, Line),
    list_map(list_map(=(0)), Zss).

'@line'([Ls|Lss], [Zs|Mss], [Zs|Zss]) :-
    '@line'(Ls, Lss, Mss, Zss).

'@line'(Ls, [], [Ls,Zs], [Zs]).
'@line'(Ls0, [Ls|Lss], [Ls0,Zs|Mss], [Zs|Zss]) :-
    Zs = [_|_],
    '@line'(Ls, Lss, Mss, Zss).


nonogram(Xss, Yss, YBoard) :-
    list_transpose(YBoard, XBoard),
    % list_map(all, Xss, Yss, XBoard, YBoard).
    % list_map(list_map(all(Xss, XBoard)), Yss, YBoard).
    all(Xss, XBoard, Yss, YBoard).

all([], [], Yss, Lss) :-
    list_map(line, Yss, Lss).
all([Xs|Xss], [Ms|Mss], Yss, Lss) :-
    line(Xs, Ms),
    all(Yss, Lss, Xss, Mss).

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
    list_length(Ls, 8),
    list_length(B, 9),
    list_map(list_equisized(Ls), B),
    Xss = [[2,1],[1,3],[5,1],[1,7],[5],[3],[4],[3]],
    list_length(Xss, 8),
    Yss = [[2],[1],[6],[1,5],[6],[2,2],[3,2],[2,1],[3]],
    list_length(Yss, 9),
    writeq(fast), nl,
    wall_time(inferences(nonogram(Xss, Yss, B))),
    writeq(slow), nl,
    wall_time(inferences(nonogram_naive(Xss, Yss, B))), % Verify.
    writeq(done), nl,
    (B == Solution -> true ; writeq(failed), nl),
    list_map(portray_clause, B), nl,
    false.

:- library("format").
