:- library("avlt").
:- library("dcg").
:- library("list").
:- library("reif").
:- library("is").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    % list_map(dif(A), Bs),
    list_map(=(A), Cs),
    bindings(Bs).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

diff(Q, S0, S) :-
    list_append(Q, S0, S1),
    '$uniques'(S1, S2),
    list_append(Q, S, S2).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% :- op( 600, xfx, <=>).
:- op( 600, xfy, =>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 200,  fy, -).
:- op( 200,  fy, +).

literal(-(_)).
literal(+(_)).

formula(S, F) :-
    phrase(formula(F, S, 0), Vs),
    bindings(Vs).

formula(-V, S, S) -->
    [V].
formula(+V, S, S) -->
    [V].
formula(F0/\F1, S0, S) -->
    { succ(S1, S0) },
    formula(F0, S1, S2),
    formula(F1, S2, S).
formula(F0\/F1, S0, S) -->
    { succ(S1, S0) },
    formula(F0, S1, S2),
    formula(F1, S2, S).
% formula(F0=>F1, S0, S) -->
%     { succ(S1, S0) },
%     formula(F0, S1, S2),
%     formula(F1, S2, S).
% formula(F0<=>F1, S0, S) -->
%     { succ(S1, S0) },
%     formula(F0, S1, S2),
%     formula(F1, S2, S).

label(E, I) :-
    copy(E, F),
    '$unique_variables'(F, I),
    list_map(list_element([0,1]), I),
    evaluate(F).

evaluate(-(0)).
evaluate(+(1)).
evaluate(E0/\E1) :-
    evaluate(E0),
    evaluate(E1), !.
evaluate(E\/_) :-
    evaluate(E), !.
evaluate(_\/E) :-
    evaluate(E), !.
% evaluate(E0=>E1) :-
%     evaluate(E0),
%     \+ evaluate(E1), !,
%     false.
% evaluate(_=>_).

% Number of variables, number of literal, conjunction of clauses
'@vlclauses'(Vn, Ln, Cs) :-
    succ(Vn0, Vn),
    list_foldl('@clause'(Vn0,Ln), Cs, s(0,[]), _).

'@clause'(Vn0, Ln, Ls, s(N0,Ess), s(N,[Es|Ess])) :-
    between(N0, Ln, N),
    list_length(Ls, N),
    list_map('@@literal', Ls, Es),
    list_foldl('@@clause'(Vn0), Es, [], _),
    list_map(@>(Es), Ess),
    list_map(term_arg0(0), Ls, Vs),
    '$uniques'(Vs, Vs).

'@@literal'(-(A), l(A,0)).
'@@literal'(+(A), l(A,1)).

'@@clause'(Vn0, E, Es, [E|Es]) :-
    term_arg0(0, E, A),
    between(0, Vn0, A),
    list_map(@>(E), Es).

'@@disj'(L, S, S\/L).

'@@conj'(C, S, S/\C).

'@disj'([L|Ls], C) :-
    list_foldl('@@disj', Ls, L, C).

'@conj'([C|Cs], E) :-
    list_foldl('@@conj', Cs, C, E).

'@cnf_to_formula'(Lss, E) :-
    list_map('@disj', Lss, Cs),
    '@conj'(Cs, E).

'@cnf_noname1'(L0, T0, T) -->
    [L],
    {   L0 =.. [N,V0],
        L =.. [N,V],
        if_(avlt_member(T0, V0), T = T0, avlt_insert(V0, _, T0, T)),
        avlt_search(T, V0, V)
    }.

'@cnf_noname0'(Ls0, T0, T) -->
    [Ls],
    { phrase(foldl('@cnf_noname1', Ls0, T0, T), Ls) }.

cnf(Vn, Ln, E) :-
    % list_equisized(Cs, _),
    list_element([[_,_],[_,_,_]], C),
    Cs = [C|_],
    '@vlclauses'(Vn, Ln, Cs0),
    avlt_empty(T), phrase(foldl('@cnf_noname0', Cs0, T, _), Cs),
    '$unique_variables'(Cs, Vs),
    list_length(Vs, Vn),
    % portray_clause(user_error, Cs),
    '@cnf_to_formula'(Cs, E).

'@cnf_from_bdd'(0) --> [].
'@cnf_from_bdd'(if(V,D0,D1)) -->
    [L],
    {   list_element([(-)-D0,(+)-D1], N-D),
        L =.. [N,V]
    },
    '@cnf_from_bdd'(D).

cnf_from_bdd(D, E) :-
    findall(Ls, phrase('@cnf_from_bdd'(D), Ls), Cs0),
    % list_reversed(Cs0, Cs1),
    avlt_empty(T), phrase(foldl('@cnf_noname0', Cs0, T, _), Cs),
    '@cnf_to_formula'(Cs, E).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    ROBDD
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bdd(0).
bdd(1).
bdd(if(V,D0,D1)) :-
    bdd(D0),
    bdd(D1),
    dif(D0, D1),
    '$atomic'(V).

'@bdd_generate'(_Vs, 0).
'@bdd_generate'(_Vs, 1).
'@bdd_generate'(Vs0, if(V,D0,D1)) :-
    list_take(V, Vs0, Vs),
    '@bdd_generate'(Vs, D0),
    '@bdd_generate'(Vs, D1),
    dif(D0, D1).

bdd_generate(Vs0, D) :-
    list_sorted(@<, Vs0, Vs),
    '@bdd_generate'(Vs, D).

bdd_from_formula(E, _) :-
    \+ ground(E), !,
    throw(error(instantiation_error,bdd_from_formula/2)).
bdd_from_formula(0, 0).
bdd_from_formula(1, 1).
bdd_from_formula(-(V), if(V,0,1)).
bdd_from_formula(+(V), if(V,1,0)).
bdd_from_formula(E0/\E1, D) :-
    bdd_from_formula(E0, D0),
    bdd_from_formula(E1, D1),
    bdd_conjunction(D0, D1, D).
bdd_from_formula(E0\/E1, D) :-
    bdd_from_formula(E0, D0),
    bdd_from_formula(E1, D1),
    bdd_disjunction(D0, D1, D).
bdd_from_formula(E0=>E1, D) :-
    bdd_from_formula(E0, D0),
    bdd_from_formula(E1, D1),
    bdd_negation(D0, D2),
    bdd_disjunction(D2, D1, D).
% Extension.
% bdd_from_formula(\E0, D) :-
%     bdd_from_formula(E0, D0),
%     bdd_negation(D0, D).
% bdd_from_formula(E0<=>E1, D) :-
%     bdd_from_formula(E0, D0),
%     bdd_from_formula(E1, D1),
%     bdd_from_formula((\E0\/E1)/\(\E1\/E0), D),
%     bdd_apply(eqv, D0, D1, D2),
%     if_(dif(D,D2), throw(bdd(D,D2)), true).

bdd_conjunction(D0, D1, D) :-
    % if_(D0=D1, D = D0, bdd_conjunction0(D0, D1, D)).
    bdd_conjunction0(D0, D1, D).

bdd_conjunction0(0, _, 0).
bdd_conjunction0(1, D, D).
bdd_conjunction0(if(V,D0,D1), D2, D) :-
    bdd_conjunction1(if(V,D0,D1), D2, D).

bdd_conjunction1(_, 0, 0).
bdd_conjunction1(D, 1, D).
bdd_conjunction1(if(V0,D0,D1), if(V1,D2,D3), D) :-
    term_compare(O, V0, V1),
    % if_(if(V0,D0,D1)=if(V1,D2,D3), D = if(V0,D0,D1), '@bdd_conjunction'(O, if(V0,D0,D1), if(V1,D2,D3), D)).
    '@bdd_conjunction'(O, if(V0,D0,D1), if(V1,D2,D3), D).

% bdd_conjunction(0, _, 0) :- !.
% bdd_conjunction(_, 0, 0) :- !.
% bdd_conjunction(1, D, D) :- !.
% bdd_conjunction(D, 1, D) :- !.
% bdd_conjunction(D, D, E) :-
%     !,
%     E = D.
% bdd_conjunction(D0, D1, D) :-
%     term_arg0(0, D0, V0),
%     term_arg0(0, D1, V1),
%     term_compare(O, V0, V1),
%     '@bdd_conjunction'(O, D0, D1, D).

'@bdd_conjunction'(<, if(V,D0,D1), D2, D) :-
    bdd_conjunction(D0, D2, D3),
    bdd_conjunction(D1, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).
'@bdd_conjunction'(=, if(V,D0,D1), if(V,D2,D3), D) :-
    bdd_conjunction(D0, D2, D4),
    bdd_conjunction(D1, D3, D5),
    if_(D4=D5, D = D4, D = if(V,D4,D5)).
'@bdd_conjunction'(>, D0, if(V,D1,D2), D) :-
    bdd_conjunction(D0, D1, D3),
    bdd_conjunction(D0, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).

bdd_disjunction(D0, D1, D) :-
    % if_(D0=D1, D = D0, bdd_disjunction0(D0, D1, D)).
    bdd_disjunction0(D0, D1, D).

bdd_disjunction0(0, D, D).
bdd_disjunction0(1, _, 1).
bdd_disjunction0(if(V,D0,D1), D2, D) :-
    bdd_disjunction1(if(V,D0,D1), D2, D).

bdd_disjunction1(D, 0, D).
bdd_disjunction1(_, 1, 1).
bdd_disjunction1(if(V0,D0,D1), if(V1,D2,D3), D) :-
    term_compare(O, V0, V1),
    % if_(if(V0,D0,D1)=if(V1,D2,D3), D = if(V0,D0,D1), '@bdd_disjunction'(O, if(V0,D0,D1), if(V1,D2,D3), D)).
    '@bdd_disjunction'(O, if(V0,D0,D1), if(V1,D2,D3), D).

% bdd_disjunction(0, D0, D) :- !, D0 = D.
% bdd_disjunction(D0, 0, D) :- !, D0 = D.
% bdd_disjunction(1, _, 1) :- !.
% bdd_disjunction(_, 1, 1) :- !.
% bdd_disjunction(D0, D0, D) :-
%     !,
%     D = D0.
% bdd_disjunction(D0, D1, D) :-
%     term_arg0(0, D0, V0),
%     term_arg0(0, D1, V1),
%     term_compare(O, V0, V1),
%     '@bdd_disjunction'(O, D0, D1, D).

'@bdd_disjunction'(<, if(V,D0,D1), D2, D) :-
    bdd_disjunction(D0, D2, D3),
    bdd_disjunction(D1, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).
'@bdd_disjunction'(=, if(V,D0,D1), if(V,D2,D3), D) :-
    bdd_disjunction(D0, D2, D4),
    bdd_disjunction(D1, D3, D5),
    if_(D4=D5, D = D4, D = if(V,D4,D5)).
'@bdd_disjunction'(>, D0, if(V,D1,D2), D) :-
    bdd_disjunction(D0, D1, D3),
    bdd_disjunction(D0, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).

bdd_negation(0, 1).
bdd_negation(1, 0).
bdd_negation(if(V,D0,D1), if(V,D2,D3)) :-
    bdd_negation(D0, D2),
    bdd_negation(D1, D3).


bdd_apply(G_3, D0, D1, D) :-
    '@bdd_apply'(G_3, D0, D1, D).

'@bdd_apply'(G_3, if(V0,D0,D1), if(V1,D2,D3), D) :-
    !,
    term_compare(O, V0, V1),
    '@bdd_apply2'(O, G_3, if(V0,D0,D1), if(V1,D2,D3), D).
'@bdd_apply'(G_3, if(V0,D0,D1), D2, D) :-
    !,
    '@bdd_apply1l'(G_3, if(V0,D0,D1), D2, D).
'@bdd_apply'(G_3, D0, if(V1,D1,D2), D) :-
    !,
    '@bdd_apply1r'(G_3, D0, if(V1,D1,D2), D).
'@bdd_apply'(G_3, D0, D1, D) :-
    call(G_3, D0, D1, D).

'@bdd_apply2'(>, G_3, D0, if(V,D1,D2), D) :-
    '@bdd_apply'(G_3, D0, D1, D3),
    '@bdd_apply'(G_3, D0, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).
'@bdd_apply2'(=, G_3, if(V,D0,D1), if(V,D2,D3), D) :-
    '@bdd_apply'(G_3, D0, D2, D4),
    '@bdd_apply'(G_3, D1, D3, D5),
    if_(D4=D5, D = D4, D = if(V,D4,D5)).
'@bdd_apply2'(<, G_3, if(V,D0,D1), D2, D) :-
    '@bdd_apply'(G_3, D0, D2, D3),
    '@bdd_apply'(G_3, D1, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).

'@bdd_apply1l'(G_3, if(V,D0,D1), D2, D) :-
    '@bdd_apply'(G_3, D0, D2, D3),
    '@bdd_apply'(G_3, D1, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).

'@bdd_apply1r'(G_3, D0, if(V,D1,D2), D) :-
    '@bdd_apply'(G_3, D0, D1, D3),
    '@bdd_apply'(G_3, D0, D2, D4),
    if_(D3=D4, D = D3, D = if(V,D3,D4)).


bdd_model(D0, M) :-
    list_foldl('@bdd_model', M, D0, 1).

'@bdd_model'(V=1, if(V,D0,_), D0).
'@bdd_model'(V=0, if(V,_,D1), D1).

bdd_variables(D, Vs) :-
    phrase('@bdd_variables'(D), Vs0),
    '$uniques'(Vs0, Vs).

'@bdd_variables'(0) --> [].
'@bdd_variables'(1) --> [].
'@bdd_variables'(if(V,D0,D1)) -->
    [V],
    '@bdd_variables'(D0),
    '@bdd_variables'(D1).

bdd_count(D, C) :-
    bdd_variables(D, Vs),
    '@bdd_count'(Vs, D, C).

'@bdd_count'(_, 0, 0).
'@bdd_count'(_, 1, 1).
'@bdd_count'([V|Vs], if(V,D0,D1), C) :-
    bdd_variables(D0, Vs0),
    bdd_variables(D1, Vs1),
    list_foldl(call, [diff(Vs0),list_length], Vs, N0),
    list_foldl(call, [diff(Vs1),list_length], Vs, N1),
    '@bdd_count'(Vs0, D0, C0),
    '@bdd_count'(Vs1, D1, C1),
    C is C0<<N0+C1<<N1.

bdd_evaluate(_, 0, 0).
bdd_evaluate(_, 1, 1).
bdd_evaluate(T, if(V,D0,D1), R) :-
    avlt_search(T, V, R0),
    '@bdd_evaluate'(T, D0, D1, R0, R).

'@bdd_evaluate'(T, _, D, 0, R) :-
    bdd_evaluate(T, D, R).
'@bdd_evaluate'(T, D, _, 1, R) :-
    bdd_evaluate(T, D, R).


mk_table(V, T0, T) -->
    { avlt_insert(V, W, T0, T) },
    [W].

bdd_counter(D, C) :-
    countall('@bdd_counter'(D), C).

'@bdd_counter'(D) :-
    bdd_variables(D, Vs),
    avlt_empty(T0),
    phrase(foldl(mk_table, Vs, T0, T), Ws),
    list_map(list_element([0,1]), Ws),
    bdd_evaluate(T, D, 1).
