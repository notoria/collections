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

list_without(_, [], []).
list_without(E, [E0|Es0], Es1) :-
    if_(dif(E, E0), [E0|Es] = Es1, Es = Es1),
    list_without(E, Es0, Es).


%

dpair([]) --> [].
dpair([E|Es]) --> map('@dpair'(E), Es), dpair(Es).

'@dpair'(E0, E) --> [dif(E0,E),dif(E,E0)].


% Gs0 = [list_element([1,2,3,4,5,6,7,8,9], _)
constraints(Gs0) :-
    list_map(call, Gs).

member(E, Es) :-
    list_element(Es, E).

member_of([L0|_], L) :-
    L0 == L.
member_of([_|Ls], L) :-
    member_of(Ls, L).

any(Lss, L) :-
    member(Ls, Lss),
    member(L0, Ls),
    L0 == L.

not(G, L) :-
    call(G, L), !,
    false.
not(_, _).

list_filter(_, [], []).
list_filter(G, [L|Ls0], Ls) :-
    call(G, L), !,
    Ls = [L|Ls1],
    list_filter(G, Ls0, Ls1).
list_filter(G, [_|Ls0], Ls) :-
    list_filter(G, Ls0, Ls).
% list_filter(G, Ls0, Ls) :-
%     list_partition(G, Ls0, Ls, _).

list_partition(_, [], [], []).
list_partition(G, [L|Ls0], Ls, Ls2) :-
    call(G, L), !,
    Ls = [L|Ls1],
    list_partition(G, Ls0, Ls1, Ls2).
list_partition(G, [L|Ls0], Ls1, [L|Ls2]) :-
    list_partition(G, Ls0, Ls1, Ls2).



group_by_key_merge_list([], []).
group_by_key_merge_list([K-V|KVs0], [K-Ls|KVs]) :-
    same_key(K, KVs0, Vs, KVs1),
    append([V|Vs], Ls0),
    '$sort'(@<, Ls0, Ls),
    group_by_key_merge_list(KVs1, KVs).

same_key(K, [K0-V|KVs0], [V|Vs], KVs) :-
    K0 == K, !,
    same_key(K, KVs0, Vs, KVs).
same_key(_, KVs, [], KVs).


list_member([], _, false).
list_member([L0|_], L, T) :-
    L0 == L, !,
    T = true.
% list_member([L|_], L, true).
list_member([_|Ls], L, T) :-
    % dif(L0, L),
    list_member(Ls, L, T).

list_vcount(Ls, N) :-
    list_vcount_(Ls, 0, N).

list_vcount_([], N, N).
list_vcount_([L|Ls], N0, N) :-
    vcounter(L, N0, N1),
    list_vcount_(Ls, N1, N).

vcounter(L, N, N) :-
    '$nonvariable'(L), !.
vcounter(_, N0, N) :-
    succ(N0, N).

box([], _).
box([Es|Ess], Fs) :-
    list_equisized(Es, Fs),
    list_map(box(Ess), Fs).

square(N, Rowss, SqrRowss) :-
    list_length(Lssss, N),
    Lssss = [_|_],
    box([Lssss,Lssss,Lssss,Lssss], Lssss),
    list_map(list_transpose, Lssss, Mssss),

    list_append(Lssss, Rowss),
    list_append(Mssss, SqrRowss).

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

% sudoku(N, BigRows) :-
%     square(N, Rowss, SqrRowss),
%     list_map(list_append, Rowss, BigRows),
%     list_map(list_append, SqrRowss, BigSqrRows),
%     list_transpose(BigRows, BigCols),
%     '$integer_mul'(N, N, N2),
%     solver(N2, BigRows, BigCols, BigSqrRows).
sudoku(N, BigRows) :-
    square(N, BigRows, BigCols, BigSqrRows, BigSqrCols),
    '$integer_mul'(N, N, N2),
    solver(N2, BigRows, BigCols, BigSqrRows).

% [](S, S).
% '.'(E, [E|S], S).
% ','(G0__0, G1__0, S0, S) :- call(G0__0, S0, S1), call(G1__0, S1, S).

line_constraints([]) --> [].
line_constraints([N|Ns]) --> constraints_(N, Ns), line_constraints(Ns).

constraints_(_, []) --> [].
constraints_(N0, [N|Ns]) --> [N0-dif(N0,N),N-dif(N,N0)], constraints_(N0, Ns).

lines_constraints([]) --> [].
lines_constraints([Line|Lines]) -->
    line_constraints(Line), lines_constraints(Lines).

all_constraints(Rows, Cols, Sqrs) -->
    lines_constraints(Rows), lines_constraints(Cols), lines_constraints(Sqrs).

filter_constraints([]) --> [].
filter_constraints([N-C|NCs]) -->
    { variable(N) }, !, [N-C], filter_constraints(NCs).
filter_constraints([_|NCs]) --> filter_constraints(NCs).

reduce_constraints([]) --> [].
reduce_constraints([N-Gs0|Gss]) -->
    { phrase(reduce_constraints_(Gs0), Gs) },
    [N-Gs],
    reduce_constraints(Gss).

reduce_constraints_([]) --> [].
reduce_constraints_([G|Gs]) -->
    { ground(G) }, !, { call(G) }, reduce_constraints_(Gs).
reduce_constraints_([G|Gs]) -->
    [G], reduce_constraints_(Gs).

apply_constraints([]) --> [].
apply_constraints([N-Gs0|Gss]) -->
    { ground(G) }, !, { call(G) }, apply_constraints(Gs).
% apply_constraints([N-G|Gs]) -->
%     { '$nonvariable'(N) }, !, apply_constraints(Gs).
apply_constraints([N-G|Gs]) -->
    [N-G], apply_constraints(Gs).

solver(N, Rows, Cols, Sqrs) :-
    phrase(all_constraints(Rows, Cols, Sqrs), Cs0),
    phrase(apply_constraints(Cs0), Cs1),
    '$sort'(@<, Cs1, Cs2),
    group_pairs_by_key(Cs2, Cs),
    list_foldl(solve(N), _, Cs, []).

solve(N2, _, Cs0, Cs) :-
    list_map(best, Cs0, Cs1),
    '$sort'(@<, Cs1, Cs2),
    list_map(term_arg0(1), Cs2, [N-Gs|Cs3]),
    between(1, N2, N),
    \+ (list_element(Gs, G), ground(G), \+ call(G)),
    phrase(reduce_constraints(Cs3), Cs).

best(V-Gs, N-(V-Gs)) :-
    term_variables(Gs, Vs),
    list_length(Vs, N0),
    list_length(Gs, N1),
    '$integer_add'(N1, N2, 0),
    N = :(N0,-N2).

% solve(N2, _, [N-Gs|Cs0], Cs) :-
%     between(1, N2, N),
%     phrase(apply_constraints([N-G|Cs0]), Cs1),
%     '$sort'(@<, Cs1, Cs).

solve_(N, Rows, Cols, Sqrs) :-
    false,
    pairs_(Rows, VVss0),
    pairs_(Cols, VVss1),
    pairs_(Sqrs, VVss2),
    append(VVss0, VVs0),
    append(VVss1, VVs1),
    append(VVss2, VVs2),
    append([VVs0, VVs1, VVs2], VVs3),
    % format("VVs3 ~q\n", [VVs3]),
    '$sort'(@<, VVs3, VVs4),
    % group_by_key_merge_list(VVs4, VVs5),
    group_pairs_by_key(VVs4, VVss4),
    pairs_keys_values(VVss4, Ks, Vss),
    relate(append, Vss, Vs0),
    relate('$sort'(@<), Vs0, Vs1),
    pairs_keys_values(VVs5, Ks, Vs1),
    % format("group ~q\n ~q\n", [VVs4, VVs5]),
    list_filter(ar(1, '$variable'), VVs5, VVs), !,
    solve1(N, VVs).


solve0(_, []).
solve0(N, [VV0|VVs0]) :-
    VVs1 = [VV0|VVs0],

    pairs_keys_values(VVs1, _, Vss1),
    % relate(list_vcount, Vss1, Cs),
    relate(list_ncount, Vss1, Cs),
    once(pairs_keys_values(CVVs0, Cs, VVs1)),
    '$sort'(@<, CVVs0, [_-(V-Vs)|CVVs]),

    pairs_keys_values(CVVs, _, VVs2),
    pairs_keys_values(VVs2, Ks, Vss2),
    relate('$sort'(@<), Vss2, Vss3),
    once(pairs_keys_values(VVs, Ks, Vss3)),

    between(1, N, V0),
    list_member(Vs, V0, false),
    % format("V0 ~q V ~q Vs ~q\nVVs ~q\n", [V0, V, Vs, VVs]),
    V = V0,
    % * (relate(portray_clause, Rows), nl),
    solve0(N, VVs).

list_ncount(Ls0, M) :-
    '$sort'(@<, Ls0, Ls),
    list_ncount_(Ls, 0, N0),
    list_vcount(Ls, N1),
    N2 is -N0,
    N3 is -N1,
    M = :(N2, N3).

list_ncount_([], N, N).
list_ncount_([L|Ls], N0, N) :-
    '$nonvariable'(L), !,
    succ(N0, N1),
    list_ncount_(Ls, N1, N).
list_ncount_([_|Ls], N0, N) :-
    list_ncount_(Ls, N0, N).

solve1(N, VVs) :-
    relate(variable(N), VVs, Vs1),
    % relate(update_variable_(Ws), Vs0, Vs1),
    relate(stat_variable, Vs1, Ms, Ns),
    once(pairs_keys_values(Ps, Ms, Ns)),
    once(pairs_keys_values(PVs0, Ps, Vs1)),
    '$sort'(@<, PVs0, PVs),
    pairs_keys_values(PVs, _, Vs),
    % show(Vs, Rows),
    solve1_(Vs).

solve1_([]).
solve1_([v(V, Dom, Ws)|Vs0]) :-
    % show(Vs0, Rows),
    member(V, Dom),
    % relate(update_variable(Vs0), Vs0, Vs1),
    % update_variables(Vs0, Vs1),
    relate(update_variable_(Ws), Vs0, Vs1),
    relate(stat_variable, Vs1, Ms, Ns),
    once(pairs_keys_values(Ps, Ms, Ns)),
    once(pairs_keys_values(PVs0, Ps, Vs1)),
    '$sort'(@<, PVs0, PVs),
    pairs_keys_values(PVs, _, Vs),
    solve1_(Vs).


variable_dif(V0, V) :-
    V0 \== V.

variable(N, V-Vs0, v(V, Ns, Vs)) :-
    '$variable'(V), !,
    n(1, N, Ns0),
    list_partition('$variable', Vs0, Vs1, Ns1),
    list_filter(variable_dif(V), Vs1, Vs),
    % list_filter(\==(V), Vs1, Vs),
    list_filter(not(member_of(Ns1)), Ns0, Ns),
    % format("~q\\~q ~q\n", [Ns0, Ns1, Ns]),
    true.

n(N0, N, Ns) :-
    compare(O, N0, N),
    n_(O, N0, N, Ns).

n_(<, N0, N, [N0|Ns]) :-
    succ(N0, N1),
    compare(O, N1, N),
    n_(O, N1, N, Ns).
n_(=, N, N, [N]).

update_variable_(Ws, v(V, Dom0, Vs0), v(V, Dom, Vs)) :-
    member(W, Ws),
    V == W,
    !,
    list_partition('$variable', Vs0, Vs, Ns),
    list_filter(not(member_of(Ns)), Dom0, Dom).
update_variable_(_, V, V).

update_variable(Vs0, v(V, Dom1, Vs1), v(V, Dom, Vs)) :-
    list_partition('$variable', Vs1, Vs, Ns),
    list_filter(v(Vs1), Vs0, Vs2),
    relate(term_arg0(1), Vs2, Doms),
    list_filter(not(member_of(Ns)), Dom1, Dom2),
    list_filter(any(Doms), Dom2, Dom).
    % Dom = [_|_],
    % format("Dom ~q\n", [Dom]).

ar(N, G, L) :-
    term_arg0(N, L, A),
    call(G, A).

wfilter(Vs, v(_, D0, Ws), Ds) :-
    list_filter(v(Ws), Vs, Vs0),
    relate(term_arg0(1), Vs0, Ds0),
    % list_filter(not(member_of(D1), D0, D),
    relate(list_filter(member_of(D0)), Ds0, Ds).

show(Vs, Rows) :-
    relate(wfilter(Vs), Vs, Dss),
    pairs_keys_values(Ps, Vs, Dss),
    format("Rows ~q\n\n~q\n\n", [Rows, Ps]).

update_variables(Vs0, Vs) :-
    once(update_variables_([], Vs0, Vs)).

update_variables_(Vs, Vs, Vs).
update_variables_(Vs0, Vs1, Vs) :-
    Vs0 \== Vs1,
    relate(update_variable(Vs1), Vs1, Vs2),
    update_variables_(Vs1, Vs2, Vs).

v(Vs0, v(V, _, _)) :-
    member(V0, Vs0),
    V == V0.

stat_variable(v(_, Dom, Vs), M, N) :-
    list_length(Dom, M0),
    list_length(Vs, N0),
    M is M0,
    N is -N0.

vselect(<, A, _, A).
vselect(=, A, _, A).
vselect(>, _, A, A).

% Accumulative member -> seq//1.
% Accumulative select -> ?.

/*
% ss([A|As0]) --> ss(A, As0, Bs, _).
ss(As) --> ss(As, Bs, Bs).
ss([], _, _) --> [].
ss([A0|As0], Bs0, Bs) -->
    [A0-Bs0],
    {   copy_term(Bs0-Bs, Cs0-Cs1),
        unify(Bs0, Cs0, Bs, Cs1),
        Bs = As0,
        Cs1 = [A0|Cs]
    },
    ss(As0, Cs0, Cs).

unify(Bs0, Cs0, Bs, Cs) :- Bs0 == Bs, Cs0 == Cs, !.
unify([B|Bs0], [B|Cs0], Bs, Cs) :-
    unify(Bs0, Cs0, Bs, Cs).

unify_except(Zs, A, B) :-
    member(Z, Zs),
    member(C, [A, B]),
    Z == C, !.
unify_except(_, A, B) :-
    ground(A),
    ground(B), !,
    A = B.
unify_except(Zs, A, B) :-
    compound(A),
    compound(B), !,
    A =.. [F|Ts0],
    B =.. [F|Ts1],
    relate(unify_except(Zs), Ts0, Ts1).
unify_except(_, A, A).
% */

pairs_([], []).
pairs_([Ls|Lss], [Ps|Pss]) :-
    pair_(Ls, Ls, Ps),
    pairs_(Lss, Pss).

pair_(_, [], []).
pair_(Vs0, [V|Vs], [V-Vs0|VVs]) :-
    pair_(Vs0, Vs, VVs).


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


% :- include("time").

test :-
    problem(N, Rows),
    portray_clause(user_output, N),
    '$stream_flush'(user_output),
    % time(sudoku(3, Rows)),
    sudoku(3, Rows),
    list_map(portray_clause(user_output), Rows),
    '$stream_flush'(user_output),
    false.
