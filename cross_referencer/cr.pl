:- library("dcg").
:- library("list").

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

variable(T) --> { variable(T) }, !, [T].
variable(_) --> [].

clause_rule(T) --> { compound(T), functor(T, :-, 2) }, !, [T].
clause_rule(_) --> [].

clause_head_body(T, _, _) :-
    variable(T), !,
    throw(error(instantiation_error,clause_head_body/3)).
clause_head_body(T, H, G) :-
    \+ subsumes_term(:-(_,_), T), !,
    H = T,
    G = true.
clause_head_body(:-(H,G), H, G).

meta(Cs0, Ms) :-
    phrase(map(clause_rule, Cs0), Cs),
    list_foldl(fn, Cs, Fs0, []),
    % list_sorted(Fs0, Fs),
    list_uniques(Fs0, Fs),
    writeq(Fs), nl,
    list_map(pi_functor, Fs, Ms0),
    list_map(meta_call, Ms0),
    list_map(meta_constr, Ms0),
    walk(Ms0, Cs, [], Vs),
    writeq(Cs0-Vs), nl,
    Ms = Ms0.

walk(Ms, Cs, Vs0, Vs) :-
    list_foldl(walk_rule(Ms), Cs, Vs0, Vs1),
    Vs0 \== Vs1, !,
    walk(Ms, Cs, Vs1, Vs).
walk(Ms, Cs, Vs, Vs).

walk_rule(Ms, (H:-G_0), Vs0, Vs) :-
    compound(G_0), !,
    functor(H, N, A),
    functor(F, N, A),
    once(list_element(Ms, F)),
    connect(H, F, Vs0, Vs1),
    list_foldl(walk_goal(Ms), [G_0], Vs1, Vs).
walk_rule(Ms, (H:-G_0), Vs, Vs).

walk_goal(Ms, G_0, Vs0, Vs) :-
    compound(G_0), !,
    functor(G_0, N, A),
    functor(F, N, A),
    once(list_element(Ms, F)),
    phrase(extract_goal(F, G_0), G_0s),
    connect(G_0, F, Vs0, Vs1),
    list_foldl(walk_goal(Ms), G_0s, Vs1, Vs).
walk_goal(Ms, G_0, Vs, Vs).

connect(G_0, F, Vs0, Vs) :-
    G_0 =.. [N|As0],
    F =.. [N|Ns],
    list_equisized(As0, Vs1),
    list_map(pair_key_value, Vs1, As0, Ns),
    list_append(Vs1, Vs0, Vs2),
    '$terms_sorted'(@<, Vs2, Vs3),
    unificator(Vs3),
    '$terms_sorted'(@<, Vs3, Vs).

unificator([]).
unificator([T0-N0,T-N|TNs]) :-
    T0 == T, !,
    % N0 = N,
    unify_marker(N0, N),
    unificator([T-N|TNs]).
unificator([_|TNs]) :-
    unificator(TNs).

unify_marker(N, N) :- !.
unify_marker(M, N) :-
    list_element([M,N], O), O == ?, !.
unify_marker(_, _).

pair_key_value(K-V, K, V).

extract_goal(F, G_0) -->
    { F =.. [N|Ns], G_0 =.. [N|Ts] },
    goal_extraction(Ns, Ts).

goal_extraction([], []) --> [].
goal_extraction([N|Ns], [_|Ts]) -->
    { variable(N) }, !,
    goal_extraction(Ns, Ts).
goal_extraction([N|Ns0], [T|Ts0]) -->
    {   list_length(Ts1, N),
        list_equisized(Ts1, Ns1),
        list_append(Ns1, Ns, Ns0),
        list_append(Ts1, Ts, Ts0)
    },
    goal_maker(T, Ts1),
    goal_extraction(Ns, Ts).

goal_maker(F, As0) -->
    { '$nonvariable'(F) }, !,
    {   F =.. [N|As1],
        list_append(As1, As0, As),
        G_0 =.. [N|As]
    },
    [G_0].
goal_maker(N, As) --> [].

pi_functor(N/A, T) :-
    functor(T, N, A).

meta_call(F) :-
    F =.. [call,A0|_], !,
    functor(F, _, A),
    succ(A0, A).
meta_call(_).

meta_constr((0,0)) :- !.
meta_constr((0;0)) :- !.
meta_constr((0->0)) :- !.
meta_constr(_).

fn(C, S0, S) :-
    findall(N/A, (subterm(C, T), compound(T), functor(T, N, A)), S0, S).

% pre-order
subterm(T0, T) :-
    compound(T0),
    T0 =.. [_|Ts],
    list_element(Ts, T1),
    subterm(T1, T).
subterm(T, T).

test :-
    false,
    Cs = [map(_,[]),(map(G_1,[E|Es]):-call(G_1,E),map(G_1,Es))],
    list_foldl(fn, Cs, Fs, []),
    writeq(Fs), nl,
    false.
test :-
    % false,
    Cs0 = [(meta(G_1):-map(G_1,[])),map(_,[]),(map(G_1,[E|Es]):-call(G_1,E),map(G_1,Es)),map(_,[],[]),(map(G_2,[E0|Es0],[E|Es]):-call(G_2,E0,E),map(G_2,Es0,Es))],
    list_map(copy_term, Cs0, Cs),
    meta(Cs, Ms),
    writeq(Ms), nl,
    false.
