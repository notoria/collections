:- library("dcg").
:- library("fold").
:- library("list").
:- library("reif").
:- library("avlt").
:- op(500, xfx, <>).
:- library("format").
:- op(950, fx, *). *(_). goal_expansion(*_, true).

sub(N, S0, S) :-
    integer_between(0, S0, N),
    '$integer_add'(N, S, S0).

pred(S0, S) :-
    succ(S, S0).


bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    % list_map(dif(A), Bs),
    list_map(=(A), Cs),
    bindings(Bs).


operators(E, S, S) --> [E].
operators(E0<>E1, S0, S) -->
    { succ(S1, S0) },
    operators(E0, S1, S2),
    operators(E1, S2, S).

operators(N, E) :-
    phrase(operators(E, N, 0), _).

e(E0<>E1, E2<>E3) :-
    succ(E2, E0),
    succ(E1, E3),
    !.
e(E0<>E1, E2<>E3) :-
    E0 = 0,
    E3 = 0,
    succ(E1, E2).

'@equation'(N, E) :-
    integer_between(0, N, I),
    operators(I, E).

'@@equation'(E0, E1) :-
    copy(E0+E1, F0+F1),
    '$unique_variables'(F0+F1, Ws),
    Ws = [0|_],
    list_chain(succ, Ws),
    F0 @< F1.

equation(N0, E0=E1) :-
    findall(E, '@equation'(N0, E), Es0),
    list_length(Es0, N1),
    succ(N2, N1),
    integer_between(0, N2, K1),
    integer_between(0, K1, K0),
    % portray_clause(user_error, e(N0,N1,K0,K1)),
    list_nth0(K0, Es0, F0),
    list_nth0(K1, Es0, F1),
    copy(F0, E0),
    copy(F1, E1),
    '$unique_variables'(E0=E1, Vs0),
    bindings(Vs0),
    if_(K0=K1, '@@equation'(E0, E1), E0 \== E1).

equations(V, E) -->
    { variable(E) }, !,
    { V = E }.
equations(V, E0<>E1) -->
    equations(V0, E0),
    equations(V1, E1),
    [V=V0<>V1].

equations(E0=E1) -->
    equations(V, E0),
    equations(V, E1).

'@eqs'(N, _=A<>B) :-
    integer_between(0, N, A),
    integer_between(0, N, B).

'@dual'(E0, E) :-
    variable(E0), !,
    E = E0.
'@dual'(E0<>E1, E3<>E2) :-
    '@dual'(E0, E2),
    '@dual'(E1, E3).

dual(N, ID0, ID1) :-
    succ(ID0, Nth0),
    call_nth(equation(N, L0=R0), Nth0),
    '@dual'(L0, L1),
    '@dual'(R0, R1),
    call_nth(equation(N, E1), Nth1),
    list_element([L1=R1,R1=L1], E), variant(E, E1), !,
    succ(ID1, Nth1).

label(N0, Vs) :-
    false,
    list_length(Vs, M0),
    '$integer_mul'(N0, M0, M),
    integer_between(0, M, S),
    list_foldl(sub, Vs, S, 0),
    list_map(integer_between(0,N0), Vs).
    % list_foldl('$integer_add', Vs, 0, S).
label(N0, Vs0) :-
    % false,
    list_reversed(Vs0, Vs),
    integer_between(0, N0, M),
    list_map(integer_between(0,M), Vs),
    list_foldl('$integer_max', Vs, 0, M).
label(N0, Vs0) :-
    false,
    list_equisized(Vs0, Vs),
    integer_between(0, N0, M),
    list_map(integer_between(0,M), Vs),
    list_foldl('$integer_max', Vs, 0, M),
    list_chain(@=<, Vs),
    list_foldl(list_select, Vs, Vs0, []).
label(N0, Vs) :-
    false,
    integer_between(0, N0, M),
    list_map(integer_between(0,M), Vs),
    once(list_foldl(abs_diff, Ds, Vs, [_])),
    list_foldl('$integer_add', Ds, 0, _).

abs_diff(D, [E0,E1|Es], [E1|Es]) :-
    '$integer_add'(D0, E1, E0),
    '$integer_abs'(D0, D).

pair(X-Y, X=Y<>(X<>((Y<>X)<>Y))).

test_table(1) :-
    N = 4,
    _Eq = (X=Y<>(X<>((Y<>X)<>Y))),
    C0 = 73,
    Eqs0 = [
        0-0,
        0-1,1-0, 1-1,
        0-2,2-0, 2-1,1-2, 2-2,
        0-3,3-0, 3-1,1-3, 2-3,3-2, 3-3
    ],
    % list_foldl(list_select, Eqs1, Eqs0, []),
    Eqs1 = Eqs0,
    list_map(pair, Eqs1, Eqs),
    succ(N0, N),
    test_small(solve(list_map(hold(N0,Ess), Eqs), _T), C0),
    countall(solve(list_map(hold(N0,Ess), Eqs), _), C),
    portray_clause(user_output, _O-C-Eqs).
test_table(2) :-
    N = 5,
    _Eq = (X=Y<>(X<>((Y<>X)<>Y))),
    C0 = 7390,
    Eqs0 = [
        0-0,
        1-0,0-1, 1-1,
        2-0,0-2, 2-1,1-2, 2-2,
        3-0,0-3, 3-1,1-3, 2-3,3-2, 3-3,
        4-0,0-4, 4-1,1-4, 2-4,4-2, 3-4,4-3, 4-4
    ],
    list_map(pair, Eqs0, Eqs),
    succ(N0, N),
    test_small(solve(list_map(hold(N0,Ess), Eqs), _T), C0),
    countall(solve(list_map(hold(N0,Ess), Eqs), _), C),
    portray_clause(user_output, _O-C-Eqs).

test_table(N, Eq, Ess, s(O-Eqs), C0, C) :-
    succ(N0, N),
    list_length(Ess, N),
    list_map(list_equisized(Ess), Ess),
    '$unique_variables'(Eq, Vs0),
    % findall(Eq, list_map(integer_between(0,N0), Vs0), Eqs0), call_nth(list_foldl(list_select, Eqs, Eqs0, []), O),
    findall(Eq, label(N0, Vs0), Eqs0), call_nth(list_foldl(list_select, Eqs, Eqs0, []), O),
    test_small(solve(list_map(hold(N0,Ess), Eqs), _T), C0),
    countall(solve(list_map(hold(N0,Ess), Eqs), _), C).

test_small(G_0, C0) :-
    call_nth(G_0, C),
    C @> C0, !,
    false.
test_small(_G_0, _C0).

table0(N, Eq, Ess) :-
    succ(N0, N),
    list_length(Ess, N),
    list_map(list_equisized(Ess), Ess),
    '$unique_variables'(Eq, Vs0),
    % findall(Eq, list_map(integer_between(0,N0), Vs0), Eqs),
    findall(Eq, label(N0, Vs0), Eqs),
    list_map(hold(N0,Ess), Eqs).

table(N, Eq, Ess) :-
    table0(N, Eq, Ess),
    succ(N0, N),
    % list_append(Ess, Es0),
    % '$uniques'(Es0, Es1),
    % list_length(Es1, M),
    % N @=< M.
    diagonal(Ess, Ds),
    list_map(integer_between(0, N0), Ds),
    '$uniques'(Ds, Ds).
table(N, Eq, Ess) :-
    false,
    % succ(N0, N),
    list_length(Es, N),
    [0|_] = Es,
    list_chain(succ, Es),
    list_equisized(Es, Ess),
    list_map(list_equisized(Es), Ess),
    '$unique_variables'(Eq, Vs0),
    phrase(equations(Eq), Eqs0),
    findall(Eqs0, list_map(list_element(Es), Vs0), Eqss),
    list_append(Eqss, Eqs1),
    Eqs = Eqs1,
    % '@eqss'(Eqs1, Eqs),
    portray_clause(user_error, Eqs0-Eqs),
    % foldl(eqss(Ess), Eqs, []),
    list_map(eqss(Ess), Eqs),
    list_append(Ess, Es0),
    '$uniques'(Es0, Es1),
    list_length(Es1, M),
    N @=< M.

all_different(Es) :-
    '$uniques'(Es, Es).

% hold(Ess, E0=E1) :-
%     portray_clause(user_error, [E0=E1,Ess]),
%     false.
% hold(N0, Ess, E0=E1) :-
%     evaluate(N0, Ess, E0, E),
%     evaluate(N0, Ess, E1, E).
hold(N0, Ess, E0=E1) :-
    list_transpose(Ess, Fss),
    evaluate(N0, Ess, E0, E),
    list_map(all_different, Ess),
    list_map(all_different, Fss),
    evaluate(N0, Ess, E1, E),
    list_map(all_different, Ess),
    list_map(all_different, Fss).

%% evaluate(_, Ess, E0, E) :-
%%     \+ subsumes(_<>_, E0), !,
%%     E = E0.
 % evaluate(N0, Ess, E, E).
 % evaluate(N0, Ess, E0<>E1, E) :-
 %     evaluate(N0, Ess, E0, E2),
 %     evaluate(N0, Ess, E1, E3),
 %     integer_between(0, N0, E2),
 %     '$list_skip_max'(E2, E2, Ess, [Es|_]),
 %     integer_between(0, N0, E3),
 %     '$list_skip_max'(E3, E3,  Es, [ E|_]).
% evaluate(_, _Ess, E0, E) :-
%     variable(E0), !,
%     E = E0.
% evaluate(_, _Ess, E0, E) :-
%     integer(E0), !,
%     E = E0.
% evaluate(_, Ess, E0<>E1, E) :-
%     evaluate(_, Ess, E0, E2),
%     evaluate(_, Ess, E1, E3),
%     list_nth0(E2, Ess, Es),
%     list_nth0(E3,  Es,  E).

compile_evaluate :-
    false,
    Is = [
        switch_on(term(1,2,2,2,5)),
        choice(try_me_else(3)),
        get(value(x(1)),x(2)),
        control(proceed),
        choice(trust_me),
        control(allocate(6)),
        get(variable(y(3)),x(0)),
        get(structure((<>)/2),x(1)),
        unify(variable(x(1))),
        unify(variable(y(5))),
        get(variable(y(0)),x(2)),
        put(variable(y(4)),x(2)),
        control(call(evaluate/3,6)),
        put(value(y(3)),x(0)),
        put(value(y(5)),x(1)),
        put(variable(y(2)),x(2)),
        control(call(evaluate/3,5)),
        put(unsafe_value(y(4)),x(0)),
        put(value(y(3)),x(1)),
        put(variable(y(1)),x(2)),
        control(call(list_nth0/3,3)),
        put(unsafe_value(y(2)),x(0)),
        put(unsafe_value(y(1)),x(1)),
        put(value(y(0)),x(2)),
        control(deallocate),
        control(execute(list_nth0/3))
    ],
    '$pdb_assemble'(evaluate/3, Is).
compile_evaluate :-
    Is = [
        switch_on(term(2,2,2,2,5)),
        choice(try_me_else(3)),
        get(value(x(2)),x(3)),
        control(proceed),
        choice(trust_me),
        control(allocate(7)),
        get(variable(y(3)),x(0)),
        get(variable(y(4)),x(1)),
        get(variable(x(0)),x(2)),
        get(structure((<>)/2),x(2)),
        unify(variable(x(2))),
        unify(variable(y(6))),
        get(variable(y(0)),x(3)),
        put(value(y(3)),x(0)),
        put(variable(y(5)),x(3)),
        control(call(evaluate/4,7)),
        put(value(y(3)),x(0)),
        put(value(y(4)),x(1)),
        put(value(y(6)),x(2)),
        put(variable(y(2)),x(3)),
        control(call(evaluate/4,6)),
        put(constant(0),x(0)),
        put(value(y(3)),x(1)),
        put(value(y(5)),x(2)),
        control(call(integer_between/3,6)),
        put(unsafe_value(y(5)),x(0)),
        put(unsafe_value(y(5)),x(1)),
        put(value(y(4)),x(2)),
        put(list,x(3)),
        set(variable(y(1))),
        set(void(1)),
        control(call('$list_skip_max'/4,4)),
        put(constant(0),x(0)),
        put(value(y(3)),x(1)),
        put(value(y(2)),x(2)),
        control(call(integer_between/3,3)),
        put(unsafe_value(y(2)),x(0)),
        put(unsafe_value(y(2)),x(1)),
        put(value(y(1)),x(2)),
        put(list,x(3)),
        set(local_value(y(0))),
        set(void(1)),
        control(deallocate),
        control(execute('$list_skip_max'/4))
    ],
    '$pdb_assemble'(evaluate/4, Is).


solve(_, false, false).
solve(G, true, T) :-
    solve(G, T).

solve(G_0, _) :-
    false,
    portray_clause(user_error, G_0),
    false.
solve(call(G_1, E), T) :-
    G_1 =.. Ts0,
    list_append(Ts0, [E], Ts),
    G_0 =.. Ts,
    solve(G_0, T).
solve(list_map(_G_1, []), true).
solve(list_map(G_1, [E|Es]), T) :-
    solve(
        (   call(G_1, E),
            list_map(G_1, Es)
        ),
        T
    ).
solve((G0,G1), T) :-
    list_foldl(solve, [G0,G1], true, T).
solve(hold(N0, Ess, E0=E1), T) :-
    solve(
        (   evaluate(N0, Ess, E0, E),
            evaluate(N0, Ess, E1, E)
        ),
        T
    ).
solve(evaluate(_N0, _Ess, E0, E), T) :-
    \+ subsumes(_<>_, E0), !,
    E = E0,
    T = true.
solve(evaluate(N0, Ess, E0<>E1, E), T) :-
    solve(
        (   evaluate(N0, Ess, E0, E2),
            evaluate(N0, Ess, E1, E3),
            integer_between(0, N0, E2),
            list_skip_max(E2, E2, Ess, [Es|_]),
            integer_between(0, N0, E3),
            list_skip_max(E3, E3,  Es, [ E|_])
        ),
        T
    ).
solve(integer_between(A, B, N), T) :-
    findall(N, integer_between(A, B, N), Ns),
    Ns \= [], !,
    T = true,
    list_element(Ns, N).
solve(integer_between(_, _, _), false).
solve(list_skip_max(S, M, Es0, Es), T) :-
    '$list_skip_max'(S, M, Es0, Es1), !,
    T = true,
    Es = Es1.
solve(list_skip_max(_, _, _Es0, _Es), false).

sequence(Ess, E0<>E1, E2<>E0) :-
    '$list_skip_max'(E0, E0, Ess, [Es|_]),
    '$list_skip_max'(E1, E1,  Es, [E2|_]).

period(N, Ess, E0, Es) :-
    '$integer_mul'(N, N, N2),
    '$integer_mul'(N, N2, N3),
    list_length(Es0, N3),
    Es0 = [E0|_],
    list_chain(sequence(Ess), Es0),
    integer_between(1, N2, L),
    list_length(Es, L),
    list_append(Es, Es, Es1),
    list_append(Es1, _, Es0), !.
period(N, Ess, E0, Es) :-
    '$integer_mul'(N, N, N2),
    list_length(Es, N2),
    Es = [E0|_],
    list_chain(sequence(Ess), Es).

'@@diagonal'(Es, [D|Ds]) :-
    list_equisized([D|Ds], [D|Es0]),
    list_append(_, [D|Es0], Es).

'@diagonal'([], []).
'@diagonal'([Es|Ess], [D|Ds]) :-
    '@@diagonal'(Es, [D|Ds]),
    '@diagonal'(Ess, Ds).

diagonal(Ess, Ds) :-
    list_equisized(Ess, Ds),
    '@diagonal'(Ess, Ds).

imply0(N, Cs, Css) :-
    call_nth(equation(N, E0), Nth0),
    succ(ID0, Nth0),
    findall(Cs0, '@imply0'(N, E0, Cs0), Css),
    '@portray_clause'(E0, Cs0, []),
    number_chars(ID0, Cs1),
    list_append(Cs2, ".\n", Cs0),
    list_append([Cs2," (",Cs1,")"], Cs).

'@imply0'(N, E0, Cs) :-
    call_nth(equation(N, E1), Nth1),
    \+ variant(E0, E1),
    subsumes(E0, E1),
    succ(ID1, Nth1),
    number_chars(ID1, Cs1),
    '@portray_clause'(E1, Cs0, []),
    list_append(Cs2, ".\n", Cs0),
    list_append([Cs2," (",Cs1,")"], Cs).

list_most(N, Es0, Es) :-
    list_length(Es0, En0),
    '$integer_min'(N, En0, En),
    list_length(Es, En),
    list_append(Es, _, Es0).

% imply1(N, D, Cs, Css) :-
%     false,
%     findall(
%         s(ID0,E0,Ts),
%         (call_nth(equation(N, E0), Nth0),succ(ID0, Nth0),portray_clause(user_error, ID0),call_step(table(D, E0, _), 8192, Ts0, []),list_map(term_arg0(2), Ts0, Ts)),
%         Qs
%     ),
%     list_length(Qs, Qn), portray_clause(user_error, Qn),
%     list_element(Qs, s(ID0,E0,Ts0)),
%     Ts0 = [_|_],
%     findall(
%         Cs1,
%         (   Ts0 = [_|_],
%             list_element(Qs, s(ID1,E1,Ts1)),
%             Ts1 = [_|_],
%             \+ variant(E0, E1),
%             % \+ (list_element(Ts1, T1), \+ list_element(Ts0, T1)),
%             \+ (list_element(Ts1, T1), \+ (list_element(Ts0, T0), subsumes(T0, T1))),
%             '@portray_clause'(E1, Cs10, []), number_chars(ID1, Cs11), list_append(Cs12, ".\n", Cs10), list_append([Cs12," (",Cs11,")"], Cs1)
%         ),
%         Css
%     ),
%     '@portray_clause'(E0, Cs00, []), number_chars(ID0, Cs01), list_append(Cs02, ".\n", Cs00), list_append([Cs02," (",Cs01,")"], Cs0),
%     Cs = Cs0,
%     true.
imply1(N, D, Cs, Css) :-
    succ(D0, D),
    call_nth(equation(N, E0), Nth0),
    succ(ID0, Nth0),
    portray_clause(user_error, ID0),
    findall(T0, table(D, E0, T0), Ts0),
    '@portray_clause'(E0, Cs00, []), number_chars(ID0, Cs01), list_append(Cs02, ".\n", Cs00), list_append([Cs02," (",Cs01,")"], Cs0),
    findall(
        Cs1,
        (   call_nth(equation(N, E1), Nth1),
            succ(ID1, Nth1),
            \+ variant(E0, E1),
            % \+ (list_element(Ts0, T0), \+ table(D, E1, T0)),
            \+ (list_element(Ts0, T0), '$unique_variables'(T0, Vs0), list_map(integer_between(0, D0), Vs0), \+ table(D, E1, T0)),
            '@portray_clause'(E1, Cs10, []), number_chars(ID1, Cs11), list_append(Cs12, ".\n", Cs10), list_append([Cs12," (",Cs11,")"], Cs1)
        ),
        Css
    ),
    Cs = Cs0,
    true.

pair_key_value(K-V, K, V).

'@graph_merge'(V-Vs0, G0, G) :-
    if_(avlt_member(G0, V), avlt_search(G0, V, Vs1), Vs1 = []),
    list_append(Vs0, Vs1, Vs),
    avlt_insert(V, Vs, G0, G).

graph(N, D, g(Vs,G)) :-
    findall(
        v(ID,E),
        (   call_nth(equation(N, E), Nth),
            succ(ID, Nth),
            dual(N, ID, ID1),
            ID@=<ID1
        ),
        Vs
    ),
    % list_map(term_arg0(1), Vs, Es),
    phrase(map(vertex(D, Vs), Vs), G0),
    avlt_empty(G1),
    list_foldl('@graph_merge', G0, G1, G2),
    avlt_list(in, lr, entry, G2, G3),
    list_map(pair_key_value, G3, Vs0, Vss0),
    list_map('$sort'(@<), Vss0, Vss),
    list_map(pair_key_value, G, Vs0, Vss).

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

vertex(D, Vs, V0) -->
    { term_arg0(0, V0, ID0) },
    { term_arg0(1, V0, E0), findall(T0, table(D, E0, T0), Ts0), Ts0 = [_|_], portray_clause(user_error, ID0) }, !,
    { phrase(map(edge(D, Ts0, V0), Vs), IDs) },
    [ID0-IDs].
vertex(_, _Vs, _V0) --> [].

edge(D, Ts0, V0, V1) -->
    {   term_arg0(1, V1, E1), succ(D0, D),
        \+ variant(V0, V1),
        (   term_arg0(1, V0, E0), subsumes(E0, E1)
        ;   \+ (\+ ground(Ts0), list_element(Ts0, T0), \+ table(D, E1, T0)), % Intersection non-empty
            \+ (list_element(Ts0, T0), '$unique_variables'(T0, Vs0), list_map(integer_between(0, D0), Vs0), \+ table(D, E1, T0))
        )
    }, !,
    { term_arg0(0, V1, ID1) },
    [ID1].
edge(_, _Ts0, _V0, _V1) --> [].


:- flag(occurs_check, false).

test :-
    compile_evaluate,
    false.
test :-
    graph(2, 4, G),
    % list_element(G, V-Vs),
    % list_map(portray_clause(user_error), G),
    portray_clause(user_output, G),
    false.
test :-
    false,
    % findall(edge(E,Es), imply1(2, 4, E, Es), Edges),
    % list_map(portray_clause(user_output), Edges),
    imply1(2, 4, E, Es),
    portray_clause(user_output, edge(E,Es)),
    false.
test :-
    false,
    integer_between(1, 3, N),
    call_nth(equation(2, Eq), Nth),
    findall(Ess, table(N, Eq, Ess), Ts),
    list_length(Ts, Tn),
    Tn @> 0,
    portray_clause(user_output, [N,Nth,Tn]),
    false.
test :-
    false,
    Nth = 303905, % X=Y<>(X<>((Y<>X)<>Y)).
    call_nth(equation(4, Eq), Nth),
    N = 5,
    % Ess = [[0,1,2,3,4],[2,4,1,0,3],[4,0,3,1,2],[1,3,4,2,0],[3,2,0,4,1]],
    % Ess = [[1,4,3,2,1],[3,1,4,0,2],[1,0,2,4,3],[4,2,1,3,0],[2,3,0,1,4]],
    % Ess = [[0,1,2,3,4],[2,3,4,0,1],[4,0,1,2,3],[1,2,3,4,0],[3,4,0,1,2]],
    Ess = [[0,1|_]|_],
    % list_length(Es, N),
    % [0|_] = Es,
    % list_chain(succ, Es),
    % list_length(Ess, N),
    % list_map(list_equisized(Ess), Ess),
    % diagonal(Ess, Ds),
    % list_map(list_element(Es), Ds),
    % dif(Es, Ds),
    % portray_clause(user_error, diagonal(Ds)),
    table(N, Eq, Ess),
    portray_clause(user_output, Nth-Eq-N-Ess),
    list_map(portray_clause(user_output), Ess),
    false.
test :-
    false,
    % Nth = 49216, % X=((X<>X)<>X)<>X,
    Nth = 298123, % X=Y<>(X<>((Y<>X)<>Y)). % Use 298059 for faster generation.
    call_nth(equation(4, Eq), Nth),
    % portray_clause(user_error, Nth-Eq),
    N = 5,
    (integer_between(5, 16, N), portray_clause(user_error, N), table(N, Eq, Ess)),
    portray_clause(user_output, Nth-Eq-N-Ess),
    list_map(portray_clause(user_error), Ess),
    false.
test :-
    false,
    % Nth = 2,
    % Nth = 55,
    call_nth(equations(3, Es), Nth),
    portray_clause(user_output, Nth-Es),
    % foldl(succ, 0, N),
    integer_between(2, 16, N),
    table(N, Es, Ess),
    portray_clause(user_output, N-Nth-Es),
    list_map(portray_clause(user_output), Ess),
    false.
test :-
    false,
    list_length(Es, _En),
    list_map(operator, Es),
    '$unique_variables'(Es, Vs),
    bindings(Vs).
