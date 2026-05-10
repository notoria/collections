% Conversion.

phase2(c(H,Gs0), i(Live,Head,Neck,Get,Body,Dead,[control(proceed)])) :-
    Live = [control(allocate(0))],
    Dead = [control(deallocate)],
    phrase(cut_neck(Gs0, Gs), Neck),
    p2_pairs(H, Gs, Ps),
    head_instr(Ps, H, Head),
    phrase(cut_get(Ps, Gs), Get),
    list_map(goal_instr(Ps), Gs, Body).
% phase2(q(Gs0), i(Live,[],Neck,Get,Body,Dead,[control(proceed)])) :-
%     Live = [control(allocate(0))],
%     Dead = [control(deallocate)],
%     phrase(cut_neck(Gs0, Gs), Neck),
%     p2_pairs((?-), Gs, Ps),
%     phrase(cut_get(Ps, Gs), Get),
%     list_map(goal_instr(Ps), Gs, Body).

cut_neck([!|Gs], Gs) --> !, [cut(neck)].
cut_neck(Gs, Gs) --> [].

cut_get(_Ps, []) --> [].
cut_get(Ps, [G|Gs]) -->
    { list_element([G|Gs], !), list_element(Ps, T-V), T == ! }, !,
    [cut(get(V))].
cut_get(_Ps, [_|_]) --> [].

p2_pairs(H, Gs, Ps) :-
    dif(H, !),
    p2_terms(pre_order, H, Ts0),
    list_map(p2_terms(post_order), Gs, Tss0),
    p2_merge([!|Ts0], Tss0, Tss1),
    list_foldl(
        list_map, [list_reversed,'$uniques'], Tss1, Tss
    ),
    list_foldl(call, [list_append,'$uniques'], Tss, Ts),
    list_equisized(Ts, Ps),
    list_map(pair_key_value, Ps, Ts, _).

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

goal_instr(Ps, T, Is) :-
    phrase(goal_instr(Ps, T), Is).

goal_instr(_Ps, T) -->
    { variable(T) }, !,
    { throw(error(instantiation_error,goal_instr//2)) }.
goal_instr(Ps, T) -->
    { T \= ! }, !,
    { term_functor(T, N/A), T =.. [N|Ts] },
    foldl(put_arg(Ps), Ts, 0, _),
    [control(call(N/A,_))].
goal_instr(Ps, !) -->
    { list_element(Ps, T-V), T == ! }, !,
    [cut(down(V))].

put_arg(Ps, T, M0, M) -->
    { variable(T) }, !,
    { list_element(Ps, T0-V), T0 == T }, !,
    { succ(M0, M) },
    [put(variable(V),x(M0))].
put_arg(_Ps, T, M0, M) -->
    { atomic(T) }, !,
    { succ(M0, M) },
    [put(constant(T),x(M0))].
put_arg(Ps, T, M0, M) -->
    { compound(T) }, !,
    { succ(M0, M) },
    {   term_functor(T, N/A),
        T =.. [N|Ts],
        pi_structure(N/A, S)
    },
    foldl(put_str(Ps), Ts, Qs, []),
    [put(S,x(M0))],
    map(set_instr(Ps, Qs), Ts).

put_str(_Ps, T, Qs0, Qs) -->
    { variable(T) }, !,
    { Qs = Qs0 }.
put_str(_Ps, T, Qs0, Qs) -->
    { atomic(T) }, !,
    { Qs = Qs0 }.
put_str(Ps, T, Qs0, Qs) -->
    { compound(T) }, !,
    {   Qs0 = [T-x(M)|Qs],
        term_functor(T, N/A),
        T =.. [N|Ts],
        pi_structure(N/A, S)
    },
    foldl(put_str(Ps), Ts, Rs, []),
    [put(S,x(M))],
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

head_instr(Ps, T, Is) :-
    phrase(head_instr(Ps, T), Is).

head_instr(_Ps, T) -->
    { variable(T) }, !,
    { throw(error(instantiation_error,head_instr//2)) }.
head_instr(_Ps, T) -->
    { atomic(T) }.
head_instr(Ps, T) -->
    { compound(T) }, !,
    { T =.. [_|Ts] },
    foldl(get_arg(Ps), Ts, 0, _).

get_arg(Ps, T, M0, M) -->
    { variable(T) }, !,
    { list_element(Ps, T0-V), T0 == T }, !,
    { succ(M0, M) },
    [get(variable(V),x(M0))].
get_arg(_Ps, T, M0, M) -->
    { atomic(T) }, !,
    { succ(M0, M) },
    [get(constant(T),x(M0))].
get_arg(Ps, T, M0, M) -->
    { compound(T) }, !,
    { succ(M0, M) },
    {   term_functor(T, N/A),
        T =.. [N|Ts0],
        pi_structure(N/A, S)
    },
    [get(S,x(M0))],
    foldl(unify_instr(Ps), Ts0, Ts, []),
    map(get_str(Ps), Ts).

% get_str(_Ps, T) -->
%     { variable(T) }, !.
% get_str(_Ps, T) -->
%     { atomic(T) }, !.
get_str(Ps, T-V) -->
    { compound(T) }, !,
    {   term_functor(T, N/A),
        T =.. [N|Ts0],
        pi_structure(N/A, S)
    },
    [get(S,V)],
    foldl(unify_instr(Ps), Ts0, Ts, []),
    map(get_str(Ps), Ts).

unify_instr(Ps, T, Ts0, Ts) -->
    { variable(T) }, !,
    { list_element(Ps, T0-V), T0 == T }, !,
    { Ts = Ts0 },
    [unify(variable(V))].
unify_instr(_Ps, T, Ts0, Ts) -->
    { atomic(T) }, !,
    { Ts = Ts0 },
    [unify(constant(T))].
unify_instr(_Ps, T, Ts0, Ts) -->
    { compound(T) }, !,
    { Ts0 = [T-x(M)|Ts] },
    [unify(variable(x(M)))].
