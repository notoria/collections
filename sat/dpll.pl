%:- library("avlt").
:- library("dcg").
:- library("list").

:- op(950, fx, *). *(_). goal_expansion(*_, true).


identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

dpll(Cs, _) :-
    \+ ground(Cs), !,
    throw(error(instantiation_error,dpll/2)).
dpll(Cs, Ls) :-
    phrase('@dpll'(Cs), Ls).

% '@dpll'(lit(L), s(Lss0,T0), s(Lss,T)) :-
%     \+ list_element(Lss0, [_]), !,
%     phrase(map(map(identity), Lss0), Ls0),
%     list_map(term_arg0(0), Ls0, Is0),
%     '$terms_uniques'(Is0, Is),
%     call_nth(list_element(Is, I), Nth), % TODO: randomly choose one.
%     list_element([false,true], V),
%     % propagation.
%     lavv(L, I, true, V),
%     avlt_insert(I, V, T0, T),
%     conjunction(I, V, Lss0, Lss).
% '@dpll'(unit(L), s(Lss0,T0), s(Lss,T)) :-
%     call_nth(list_select([L], Lss0, Lss1), 1),
%     % propagation.
%     lavv(L, I, true, V),
%     avlt_insert(I, V, T0, T),
%     conjunction(I, V, Lss1, Lss).

'@dpll'([]) --> [].
'@dpll'([C|Cs]) --> '@@dpll'([C|Cs]).

% '@@dpll'(Cs0) -->
%     { *portray_clause(user_output, dpll(Cs0)), false }.
'@@dpll'(Cs0) -->
    % Unit Propagation
    { call_nth(list_select([L], Cs0, Cs1), 1) }, !,
    { propagate(L, Cs1, Cs) },
    [L],
    '@dpll'(Cs).
'@@dpll'(Cs0) -->
    % Pure literal elimination
    {   phrase(map(map(identity), Cs0), Ls0),
        '$uniques'(Ls0, Ls),
        list_element(Ls, L),
        literal_negated(L, N),
        list_map(dif(N), Ls)
    }, !,
    { propagate(L, Cs0, Cs) },
    [L],
    '@dpll'(Cs).
'@@dpll'(Cs0) -->
    { list_element(Cs0, []) }, !,
    { false }.
'@@dpll'(Cs0) -->
    % Choice
    { choice(Cs0, WVs),  [_-V|_] = WVs },
    %% { portray_clause(user_output, choice(Cs0,WVs)) },
    % {   phrase(map(map(identity), Cs0), Ls0),
    %     list_map(literal_variable, Ls0, Vs0),
    %     '$uniques'(Vs0, Vs),
    %     % '$counts'(Vs0, Vs, Cs),
    %     call_nth(list_element(Vs, V), _), % random choice
    % },
    % { literal_variable(L, V), Cs = [[L]|Cs0] },
    { literal_variable(L, V), propagate(L, Cs0, Cs) },
    '@dpll'(Cs).

choice(Cs, WVs) :-
    phrase(map(choice, Cs), WVs0),
    merge(WVs0, WVs1),
    '$sort'(@>, WVs1, WVs).

merge(WVs0, WVs) :-
    list_split(WVs0, WVs1, [W0-V,W1-V]), !,
    '$float_add'(W0, W1, W),
    merge([W-V|WVs1], WVs).
merge(WVs, WVs).

choice(C) --> { list_length(C, K) }, map(jw2(K), C).

jw2(K, L) -->
    {   literal_variable(L, V),
        '@float_pow'(2.0, K, W0),
        '$float_mul'(W, W0, 1.0)
    },
    [W-V].

'@float_pow'(B0, E0, R) :-
    E0 @> 0,
    '$integer_and'(E0, 1, 0), !,
    '$integer_shr'(1, E0, E),
    '$float_mul'(B0, B0, B),
    '@float_pow'(B, E, R).
'@float_pow'(B, E0, R) :-
    E0 @> 0,
    '$integer_and'(E0, 1, 1), !,
    '$integer_add'(1, E, E0),
    '@float_pow'(B, E, R0),
    '$float_mul'(B, R0, R).
'@float_pow'(_B, 0, 1.0).

%  '$float_exp'(B, E0, E). % E #= B^E0, E #= exp(ln(B)*E0)
%  '$float_log'(B, E0, E). % E #= log(B, E0)
%  '$float_pow'(N, E0, E). % E #= E0^N
%  '$float_nrt'(N, E0, E). % E #= E0^(1/N)
%  '$float_tri'(B, E, R).

% '@dpll'(_, Lss0, Lss) -->
%     % Pure Literal Elimination
%     {   phrase(map(map(identity), Lss0), Ls),
%         phrase(map(positive, Ls), Ps0),
%         '$terms_uniques'(Ps0, Ps1),
%         list_map(term_arg0(0), Ps1, Ps),
%         phrase(map(negative, Ls), Ns0),
%         '$terms_uniques'(Ns0, Ns1),
%         list_map(term_arg0(0), Ns1, Ns),
%         list_append(Ps, Ns, As0),
%         '$terms_singles'(As0, As),
%         list_split(As, Ps, _),
%     },
%     [].

'@resolvent'(V, C0, C1, C) :-
    list_foldl(list_select, [L0,L1], [+(V),-(V)], []),
    list_select(L0, C0, C2),
    list_select(L1, C1, C3),
    list_append(C2, C3, C4),
    '$uniques'(C4, C).

resolvent(V, C0, C1, C) :-
    findall(V-C, '@resolvent'(V, C0, C1, C), VCs),
    list_element(VCs, V-C).

literal_variable(+(V), V).
literal_variable(-(V), V).

literal_negated(+(V), -(V)).
literal_negated(-(V), +(V)).

positive(+(A)) --> [+(A)].
positive(-(_)) --> [].

negative(+(_)) --> [].
negative(-(A)) --> [-(A)].

not(false, true).
not(true, false).

% literal atom value value
lavv(-(I), I, Tl, Ti) :-
    not(Tl, Ti).
lavv(+(I), I, T, T).

% literal atom
la(+(A), A).
la(-(A), A).

conjunction(I, V, Lss0, Lss) :-
    phrase(map(disjunction(I, V), Lss0), Lss),
    list_map(dif([]), Lss).

disjunction(I, V, Ls0, Ls) :-
    phrase(disjunction(I, V, Ls0), Ls).

disjunction(I, V, Ls0) -->
    { lavv(L, I, true, V), list_element(Ls0, L) }, !.
disjunction(I, V, Ls0) -->
    { lavv(L, I, false, V), list_select(L, Ls0, Ls) }, !,
    [Ls].
disjunction(_I, _V, Ls0) --> [Ls0].

'@propagate'(L0, Ls0) -->
    { list_element(Ls0, L0) }, !.
'@propagate'(L0, Ls0) -->
    { literal_negated(L0, L), list_select(L, Ls0, Ls) }, !,
    [Ls].
'@propagate'(_L0, Ls0) --> [Ls0].

propagate(L, Lss0, Lss) :-
    phrase(map('@propagate'(L), Lss0), Lss).


:- library("format").

:- include("generate.pl").
:- op(0, fy, -).

test :-
    between(0, 5, Vn),
    list_element([[[_,_]|_],[[_,_,_]|_]], Cs),
    call_nth(generate(Vn, 3, Cs), Nth),
    % \+ (list_element(Cs, C), list_foldl(list_select, [+(V),-(V)], C, _)),
    phrase(map(map(identity), Cs), Ls0),
    list_map(literal_variable, Ls0, Vs0),
    '$uniques'(Vs0, Vs),
    list_length(Vs, Vn),
    % portray_clause(user_output, Cs),
    countall(dpll(Cs, Ls), 1), dpll(Cs, Ls), list_length(Ls, 3),
    % portray_clause(user_output, Vn-Nth-Cs),
    portray_clause(user_output, Vn-Nth-Cs-Ls),
    false.
