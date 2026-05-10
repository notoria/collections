% Conversion.

phase2(s1(H,Gs0), s2(Live,Head,Neck,Get,Body,Dead,[control(proceed)])) :-
    Live = [control(allocate(0))],
    phrase(cut_neck(Gs0, Gs), Neck),
    p2_pairs(H, Gs, Ps, W0),
    phrase(head_instr(Ps, H, W0, W1), Head),
    phrase(cut_get(Ps, Gs), Get),
    phrase(foldl('@goal_instr'(Ps), Gs, W1, _), Body),
    Dead = [control(deallocate)].

cut_neck([!|Gs], Gs) --> !, [cut(neck)].
cut_neck(Gs, Gs) --> [].

cut_get(_Ps, []) --> [].
cut_get(Ps, [G|Gs]) -->
    { list_element([G|Gs], !), list_element(Ps, T-V), T == ! }, !,
    [cut(get(V))].
cut_get(_Ps, [_|_]) --> [].

p2_pairs(H, Gs, Ps, W) :-
    dif(H, !),
    p2_terms(pre_order, H, Ts0),
    list_map(p2_terms(post_order), Gs, Tss0),
    p2_merge([!|Ts0], Tss0, Tss1),
    list_foldl(
        list_map, [list_reversed,'$uniques'], Tss1, Tss
    ),
    list_foldl(call, [list_append,'$uniques'], Tss, Ts),
    list_equisized(Ts, Ps),
    list_map(pair_key_value, Ps, Ts, Ws),
    list_foldl(p2_w, Ws, 0, W).
    % list_map(copy(w(_)), Ws),
    % '$unique_variables'(Ws, Vs),
    % p2_variables(Vs, W).

p2_variables([], 0).
p2_variables([V|Vs], W) :-
    V = 0,
    list_chain(succ, [V|Vs]),
    list_last([V|Vs], W).

p2_w(w(N0), N0, N) :-
    succ(N0, N).

p2_terms(_G_2, G, _Ts) :-
    variable(G), !,
    throw(error(instantiation_error,p2_terms/3)).
p2_terms(G_2, G, Ts) :-
    G \= !,
    call(G_2, G, Ts0),
    phrase(map(p2_vc, Ts0), Ts).
p2_terms(_G_2, !, [!]).

p2_vc(T) --> { variable(T) }, !, [T].
p2_vc(T) --> { atomic(T) }, !.
p2_vc(T) --> { compound(T) }, !.
% p2_vc(T) --> { compound(T) }, !, [T]. % General version.

p2_merge(Ts0, [], [Ts0]).
p2_merge(Ts0, [Ts1|Tss], [Ts|Tss]) :-
    list_append(Ts0, Ts1, Ts).

pi_structure(PI, T) :-
    if_(PI = ('.')/2, T = list, T = structure(PI)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Goal
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

'@goal_instr'(Ps, T, W0, W) -->
    { phrase(goal_instr(Ps, T, W0, W), Is) },
    [Is].

goal_instr(_Ps, G, _, _) -->
    { variable(G) }, !,
    { throw(error(instantiation_error,goal_instr//4)) }.
goal_instr(Ps, G, W0, W) -->
    { G \= ! }, !,
    { term_functor(G, PI), G =.. [_|As0], index(As0, As) },
    foldl(put_arg(Ps), As, W0, W),
    [control(call(PI))].
goal_instr(Ps, !, W0, W) -->
    { list_element(Ps, T-V), T == ! }, !,
    { W = W0 },
    [cut(down(V))].

put_arg(Ps, N-T, W0, W) -->
    { variable(T) }, !,
    { list_element(Ps, T0-V), T0 == T }, !,
    { W = W0 },
    [put(variable(V),x(N))].
put_arg(_Ps, N-T, W0, W) -->
    { atomic(T) }, !,
    { W = W0 },
    [put(constant(T),x(N))].
put_arg(Ps, N-T, W0, W) -->
    { compound(T) }, !,
    {   term_functor(T, PI),
        T =.. [_|Ts],
        pi_structure(PI, S)
    },
    foldl(put_str(Ps), Ts, Qs-W0, []-W),
    [put(S,x(N))],
    map(set_instr(Ps, Qs), Ts).

put_str(_Ps, T, Qs0-W0, Qs-W) -->
    { variable(T) }, !,
    { Qs = Qs0, W = W0 }.
put_str(_Ps, T, Qs0-W0, Qs-W) -->
    { atomic(T) }, !,
    { Qs = Qs0, W = W0 }.
put_str(Ps, T, Qs0-W0, Qs-W) -->
    { compound(T) }, !,
    {   Qs0 = [T-w(W0)|Qs],
        succ(W0, W1),
        term_functor(T, PI),
        T =.. [_|Ts],
        pi_structure(PI, S)
    },
    foldl(put_str(Ps), Ts, Rs-W1, []-W),
    [put(S,w(W0))],
    map(set_instr(Ps, Rs), Ts).

set_instr(Ps, _Rs, T) -->
    { variable(T) }, !,
    { list_element(Ps, T0-V), T0 == T }, !,
    [set(variable(V))].
set_instr(_Ps, _Rs, T) -->
    { atomic(T) }, !,
    [set(constant(T))].
set_instr(_Ps, Rs, T) -->
    { compound(T) }, !,
    { list_element(Rs, T0-V), T0 == T }, !,
    [set(variable(V))].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Head
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

head_instr(_Ps, H, _, _) -->
    { variable(H) }, !,
    { throw(error(instantiation_error,head_instr//4)) }.
head_instr(Ps, H, W0, W) -->
    { H =.. [_|As0], index(As0, As) }, foldl(get_arg(Ps), As, W0, W).

get_arg(Ps, N-T, W, W) -->
    { variable(T) }, !,
    { list_element(Ps, T0-V), T0 == T }, !,
    [get(variable(V),x(N))].
get_arg(_Ps, N-T, W, W) -->
    { atomic(T) }, !,
    [get(constant(T),x(N))].
get_arg(Ps, N-T, W0, W) -->
    { compound(T) }, !,
    {   term_functor(T, PI),
        T =.. [_|Ts0],
        pi_structure(PI, S)
    },
    [get(S,x(N))],
    foldl(unify_instr(Ps), Ts0, Ts-W0, []-W1),
    foldl(get_str(Ps), Ts, W1, W).

% get_str(_Ps, T, W, W) -->
%     { variable(T) }, !.
% get_str(_Ps, T, W, W) -->
%     { atomic(T) }, !.
get_str(Ps, T-V, W0, W) -->
    { compound(T) }, !,
    {   term_functor(T, PI),
        T =.. [_|Ts0],
        pi_structure(PI, S)
    },
    [get(S,V)],
    foldl(unify_instr(Ps), Ts0, Ts-W0, []-W1),
    foldl(get_str(Ps), Ts, W1, W).

unify_instr(Ps, T, Ts0-W0, Ts-W) -->
    { variable(T) }, !,
    { list_element(Ps, T0-V), T0 == T }, !,
    { Ts = Ts0, W = W0 },
    [unify(variable(V))].
unify_instr(_Ps, T, Ts0-W0, Ts-W) -->
    { atomic(T) }, !,
    { Ts = Ts0, W = W0 },
    [unify(constant(T))].
unify_instr(_Ps, T, Ts0-W0, Ts-W) -->
    { compound(T) }, !,
    { Ts0 = [T-w(W0)|Ts], succ(W0, W) },
    [unify(variable(w(W0)))].
