:- library("dcg").
:- library("list").
:- library("reif").


% Tool

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

id(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

% [](S, S).
% '.'(E, [E|S], S).
% ','(G0__0, G1__0, S0, S) :- call(G0__0, S0, S1), call(G1__0, S1, S).

list_without(_, [], []).
list_without(E, [E0|Es0], Es1) :-
    if_(dif(E, E0), [E0|Es] = Es1, Es = Es1),
    list_without(E, Es0, Es).


%

box([], _).
box([Es|Ess], Fs) :-
    list_equisized(Es, Fs),
    list_map(box(Ess), Fs).

square(N, Rows, Cols, SqrsR, SqrsC) :-
    list_length(Lssss, N),
    Lssss = [_|_],
    box([Lssss,Lssss,Lssss,Lssss], Lssss),

    list_append(Lssss, Lsss),
    list_map(list_append, Lsss, Rows),
    list_transpose(Rows, Cols),

    list_map(list_transpose, Lssss, Mssss),

    list_append(Mssss, Msss),
    list_map(list_append, Msss, SqrsR),

    list_map(list_transpose, Msss, Nsss),
    list_map(list_append, Nsss, SqrsC).

sudoku(N, BigRows) :-
    square(N, BigRows, BigCols, BigSqrRows, BigSqrCols),
    '$integer_mul'(N, N, N2),
    solver(N2, BigRows, BigCols, BigSqrRows).

% solver(N, Rss, Css, Sss) :-
%     list_append(Rss, Es0),
%     Es0 ins 1..N,
%     list_map(all_distinct, Rss),
%     list_map(all_distinct, Css),
%     list_map(all_distinct, Sss),
%     labeling([], Es0).
solver(N, Rss, Css, Sss) :-
    list_append(Rss, Es0),
    '$sort'(@<, Es0, Es),
    findall(E, between(1, N, E), Domain),
    list_map(constraints0(N, Domain), Es, Gs0),
    phrase(map(gsimplify, Gs0), Gs1),
    phrase(dpairs(Rss, Css, Sss), As0),
    '$sort'(@<, As0, As1),
    phrase(map(gsimplify, As1), As),
    ac3(As, Gs1, Gs),
    % writeq(Gs1-Gs), nl, '$stream_flush'(user_output),
    list_foldl(label, Gs, s(Gs,As), _/*s([],[])*/).
    % list_map(label(As), Gs).
    % list_map(call, Gs),
    % list_map(call, As).

dom(_, Es, E) :-
    list_element(Es, E).

constraints0(N, D, E, dom(N,D,E)).

dpairs(Rss, Css, Sss) --> map(dpair, Rss), map(dpair, Css), map(dpair, Sss).

dpair([]) --> [].
dpair([E|Es]) --> map('@dpair'(E), Es), dpair(Es).

'@dpair'(E0, E) --> [dif(E0,E),dif(E,E0)].

gsimplify(dom(_,D,E)) -->
   { nonvariable(E) }, !,
   { list_element(D, E) },
   [dom(1,[E],E)].
gsimplify(G) --> [G].

simplify(G) -->
   { ground(G) }, !,
   { call(G) }.
simplify(G) --> [G].

ac3(As, [], []).
ac3(As, [G0|Gs0], Gs) :-
    ac3_loop(As, As, s(As,[G0|Gs0]), s([],Gs1)),
    % Gs = Gs1.
    '$sort'(@<, Gs1, Gs).

ac3_loop(Zs, [], S, S).
ac3_loop(Zs, [A0|As0], S0, S) :-
    list_foldl(ac3_simplify(Zs), [A0|As0], S0, S1),
    s(As,_) = S1,
    ac3_loop(Zs, As, S1, S).

ac3_simplify(Zs, _, s([dif(E0,E1)|As0],Gs0), s(As,Gs)) :-
    nonvariable(E0),
    nonvariable(E1), !,
    As = As0,
    Gs = Gs0.
ac3_simplify(Zs, _, s([dif(E0,E1)|As0],Gs0), s(As,Gs)) :-
    nonvariable(E0), !,
    As = As0,
    Gs = Gs0.
ac3_simplify(Zs, _, s([dif(E0,E1)|As0],Gs0), s(As,[G|Gs])) :-
    nonvariable(E1), !,
    list_select(dom(_,D0,F0), Gs0, Gs),
    F0 == E0, !,
    list_without(E1, D0, D),
    list_length(D, N),
    G = dom(N,D,E0),
    update_arcs(Zs, E0, D0, D, As0, As).
ac3_simplify(Zs, _, s([dif(E0,E1)|As0],Gs0), s(As,[G|Gs])) :-
    list_select(dom(_,D0,F0), Gs0, Gs),
    F0 == E0,
    list_element(Gs, dom(_,D1,F1)),
    F1 == E1, !,
    D = [_|_],
    phrase(map(update_domain(D1), D0), D),
    list_length(D, N),
    G = dom(N,D,E0),
    update_arcs(Zs, E0, D0, D, As0, As).

update_domain(D, E0) --> { list_element(D, E), E \== E0 }, !, [E0].
update_domain(_, _) --> [].

update_arcs(Zs, E, D0, D, As0, As) :-
    if_(D0 = D, As = As0, add_arcs(Zs, E, As0, As)).

add_arcs(Zs, E, As0, As) :-
    phrase(map('@add_arcs'(E), Zs), As1, As0),
    '$sort'(@<, As1, As).

'@add_arcs'(E0, dif(F0,F)) --> { E0 == F }, !, [dif(F0,F)].
'@add_arcs'(_, _) --> [].

label(As, G) :-
    call(G),
    list_map(gcall, As).
    % \+ (
    %     list_element(As, A),
    %     ground(A),
    %     \+ call(A)
    % ).

gcall(A) :-
    ground(A), !,
    call(A).
gcall(_).

label(_, s([G|Gs0],As0), s(Gs,As)) :-
    call(G),
    % list_map(gcall, As0),
    phrase(map(simplify, As0), As),
    % As = As0,
    % Gs = Gs1,
    ac3(As, Gs0, Gs),
    % writeq(Gs1-Gs), nl, '$stream_flush'(user_output),
    true.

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


:- include("statistics/wall_time").
:- include("statistics/inferences").

test :-
    problem(N, Rows),
    portray_clause(user_output, N),
    '$stream_flush'(user_output),
    wall_time(inferences(sudoku(3, Rows))),
    % sudoku(3, Rows),
    list_map(portray_clause(user_output), Rows), nl,
    '$stream_flush'(user_output),
    false.
