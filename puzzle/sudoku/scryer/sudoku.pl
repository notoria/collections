:- use_module(library(clpz)).
:- use_module(library(lists)).


box([], _).
box([Es|Ess], Fs) :-
    same_length(Es, Fs),
    maplist(box(Ess), Fs).

square(N, Rows, Cols, SqrsR, SqrsC) :-
    length(Lssss, N),
    Lssss = [_|_],
    box([Lssss,Lssss,Lssss,Lssss], Lssss),

    append(Lssss, Lsss),
    maplist(append, Lsss, Rows),
    transpose(Rows, Cols),

    maplist(transpose, Lssss, Mssss),

    append(Mssss, Msss),
    maplist(append, Msss, SqrsR),

    maplist(transpose, Msss, Nsss),
    maplist(append, Nsss, SqrsC).

sudoku(N, BigRows) :-
    square(N, BigRows, BigCols, BigSqrRows, BigSqrCols),
    N2 #= N*N,
    solver(N2, BigRows, BigCols, BigSqrRows).

solver(N, Rss, Css, Sss) :-
    append(Rss, Es0),
    Es0 ins 1..N,
    maplist(all_distinct, Rss),
    maplist(all_distinct, Css),
    maplist(all_distinct, Sss),
    labeling([], Es0).


% Test

% Source: https://www.metalevel.at/sudoku/sudoku.pl
problem(1, P) :- % shokyuu
        P = [[1,_,_,8,_,4,_,_,_],
             [_,2,_,_,_,_,4,5,6],
             [_,_,3,2,_,5,_,_,_],
             [_,_,_,4,_,_,8,_,5],
             [7,8,9,_,5,_,_,_,_],
             [_,_,_,_,_,6,2,_,3],
             [8,_,1,_,_,_,7,_,_],
             [_,_,_,1,2,3,_,8,_],
             [2,_,5,_,_,_,_,_,9]].

problem(2, P) :-  % shokyuu
        P = [[_,_,2,_,3,_,1,_,_],
             [_,4,_,_,_,_,_,3,_],
             [1,_,5,_,_,_,_,8,2],
             [_,_,_,2,_,_,6,5,_],
             [9,_,_,_,8,7,_,_,3],
             [_,_,_,_,4,_,_,_,_],
             [8,_,_,_,7,_,_,_,4],
             [_,9,3,1,_,_,_,6,_],
             [_,_,7,_,6,_,5,_,_]].

problem(3, P) :-
        P = [[1,_,_,_,_,_,_,_,_],
             [_,_,2,7,4,_,_,_,_],
             [_,_,_,5,_,_,_,_,4],
             [_,3,_,_,_,_,_,_,_],
             [7,5,_,_,_,_,_,_,_],
             [_,_,_,_,_,9,6,_,_],
             [_,4,_,_,_,6,_,_,_],
             [_,_,_,_,_,_,_,7,1],
             [_,_,_,_,_,1,_,3,_]].


:- use_module(library(time)).

print(T) :-
    writeq(T), nl.

test :-
    problem(N, Rows),
    writeq(N), nl,
    time(sudoku(3, Rows)),
    maplist(print, Rows), nl,
    false.
