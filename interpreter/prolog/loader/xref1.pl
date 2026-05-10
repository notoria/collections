:- library("dcg").
:- library("avlt").
:- library("list").
:- library("reif").
:- include("loader").
:- op(950, fx, *). *(_). goal_expansion(*_, true).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).


tfilter(_G_2, [], []).
tfilter(G_2, [E|Es], Fs0) :-
    if_(call(G_2, E), [E|Fs] = Fs0, Fs = Fs0),
    tfilter(G_2, Es, Fs).

tpartition(_G_2, [], [], []).
tpartition(G_2, [E|Es], Fs0, Gs0) :-
    if_(call(G_2, E), [E|Fs]-Gs = Fs0-Gs0, Fs-[E|Gs] = Fs0-Gs0),
    tpartition(G_2, Es, Fs, Gs).

build(N, T, A0) :-
    T =.. [N,A0].

build(N, T, A0, A1) :-
    T =.. [N,A0,A1].

build(N, T, A0, A1, A2) :-
    T =.. [N,A0,A1,A2].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

xref(Cs, G, Ms0, Ms) :-
    avlt_empty(Ms1),
    list_foldl(insert2, Ms0, Ms1, Ms2),
    list_map(clause_indicator, Cs, PIs0),
    '$uniques'(PIs0, PIs),
    % portray_clause(user_error, PIs),
    list_map(pf_term, PIs, Ms3),
    '$unique_variables'(Ms3, Vs),
    list_map(=(?), Vs),
    list_foldl(insert2, Ms3, Ms2, Ms4),
    % avlt_values(in, Ms4, _Ms0), portray_clause(user_error, _Ms0),

    % list_foldl(meta_inference(Cs), _, Ms1, Ms), \+ meta_inference(Cs, _, Ms, _),
    meta_inference(Cs, Ms4, Ms5),
    % avlt_list(in, lr, value, Ms5, _Ms1), portray_clause(user_error, meta(_Ms1)),
    meta_simplify(Ms5, Ms),
    avlt_list(in, lr, value, Ms, _Ms), portray_clause(user_error, meta(_Ms)),
    meta_graph(Ms, Cs, G),
    % portray_clause(user_error, graph(G)),

    *meta_inferencer(Metas1, _Clauses),
    *'$unique_variables'(Metas1, Vs),
    *list_map(=(?), Vs),
    *portray_clause(user_error, Metas1),
    *_Metas = Metas1.

term_clause(T, C) :-
    term_functor(T, N/A),
    atom(N),
    if_(N/A = (:-)/2, C = T, C = (T:-true)).

pf_term(PI, T) :-
    term_functor(T, PI).

clause0((H:-G), (N/A)-(H:-G)) :-
    term_functor(H, N/A).

clause_indicator((H:-_), N/A) :-
    term_functor(H, N/A),
    atom(N).

pi_clause(PI, (H:-_), T) :-
    term_functor(H, N/A),
    atom(N),
    call(PI = N/A, T).

clauses_predicates(Cs, Ps) :-
    list_map(clause0, Cs, Es0),
    list_map(term_arg0(0), Es0, Ks),
    avlt_empty(Ps0),
    list_foldl(insert0, Ks, Ps0, Ps1),
    list_foldl(insert1, Es0, Ps1, Ps).

insert0(K, Ps0, Ps) :-
    avlt_insert(K, [], Ps0, Ps).

insert1(K-V, Ps0, Ps) :-
    avlt_search(Ps0, K, Vs0),
    list_append(Vs0, [V], Vs),
    avlt_insert(K, Vs, Ps0, Ps).

insert2(M0, Ms0, Ms) :-
    term_functor(M0, PI),
    avlt_search(Ms0, PI, M1), !,
    meta_merge(M1, M0, M),
    avlt_insert(PI, M, Ms0, Ms).
insert2(M0, Ms0, Ms) :-
    term_functor(M0, PI),
    avlt_insert(PI, M0, Ms0, Ms).

insert3(K, T0, T) :-
    avlt_empty(V),
    avlt_insert(K, V, T0, T).

insert4(M, Ms0, Ms) :-
    term_functor(M, PI),
    avlt_insert(PI, M, Ms0, Ms).

simplify(T0, T) :-
    T0 =.. [N|Ts0],
    % phrase(map(unknown, Ts0), Ts),
    phrase(map(variable, Ts0), Ts),
    T =.. [N|Ts].

simplify_head((H0:-G), (H:-G)) :-
    simplify(H0, H).

unify_head(H, (H:-_)).

meta_inference(Cs, Ms0, Ms) :-
    meta_inference(Cs, _, Ms0, Ms1), !,
    meta_inference(Cs, Ms1, Ms).
meta_inference(_Cs, Ms, Ms).

meta_inference(Cs0, _, M0, _M) :-
    false,
    list_element(Cs0, (H:-_)),
    term_functor(H, PI),
    \+ avlt_search(M0, PI, _),
    tfilter(pi_clause(PI), Cs0, Cs1),
    copy(Cs1, Cs2),
    list_map(simplify_head, Cs2, Cs3),
    list_map(unify_head(_), Cs3, Cs),
    list_map(meta_equation(M0), Cs, Eqss),
    list_append(Eqss, _Eqs),
    throw(unimplemented).

meta_inference(Cs, _, Ms0, Ms) :-
    avlt_element(in, lr, entry, Ms0, PI-M0),
    term_functor(H0, PI),
    list_element(Cs, (H0:-G0)),
    copy((H0:-G0), (H1:-G1)),
    % list_foldl(meta_equation(Ms0), _, s(H,G), s(H,_)),
    phrase(meta_equation(Ms0, G1), Eqs),
    head_meta(H1, M1),
    % portray_clause(user_error, mi(Eqs,M0,M1,G)),
    list_map(call, Eqs),
    '$unique_variables'(M1, Vs1),
    list_map(=(?), Vs1),
    % portray_clause(user_error, mi(M0,M1)),
    dif(M0, M1),
    % portray_clause(user_error, mi0(M0,M1,((H0:-G0)))),
    meta_merge(M1, M0, M), !,
    portray_clause(user_error, meta_inference(M0,M)),
    avlt_insert(PI, M, Ms0, Ms).

meta_inferencer(Ms, Cs) :-
    copy(Ms, Ns),
    list_map(meta_equationer(Ms), Cs),
    \+ variant(Ms, Ns), !,
    meta_inferencer(Ms, Cs).
meta_inferencer(_, _).

meta_equationer(Ms, (H0:-B0)) :-
    % portray_clause(user_error, clause(H0)),
    copy((H0:-B0), (H1:-G)),
    remake_head(H1, H),
    term_functor(H, PI),
    term_functor(M, PI),
    once(list_element(Ms, M)),
    phrase(meta_equation(Ms, G), Eqs),
    % portray_clause(user_error, eqs(G-Eqs)),
    list_map(call, Eqs),
    % portray_clause(user_error, meta(M)),
    \+ subsumes(H, M),
    M = H.
meta_equationer(_, _).

head_meta(H, M) :-
    H =.. [N|As0],
    phrase(map(unknown, As0), As),
    M =.. [N|As].

unknown(T) -->
    { variable(T) }, !,
    [T].
unknown(_) --> [?].

meta_term(M, T) :-
    M =.. [N|As0],
    phrase(map('@meta_term', As0), As),
    T =.. [N|As].

'@meta_term'(N) -->
    { integer(N) }, !,
    [N].
'@meta_term'(?) --> [_].

meta_merge(M0, S0, _) :-
    meta_term(M0, U0),
    meta_term(S0, U),
    U \= U0, !,
    throw(error(meta_error(M0,S0),meta_interence/4)).
meta_merge(M0, S0, S) :-
    meta_term(M0, T0),
    meta_term(S0, S),
    % portray_clause(user_error, merge(T0,S)),
    \+ subsumes(T0, S),
    S = T0,
    '$unique_variables'(S, Vs),
    list_map(=(?), Vs).
%     % M0 =.. [N|As0],
%     % S0 =.. [N|As1],
%     % list_map('@meta_merge', As0, As1, As),
%     % S =.. [N|As].
% 
% '@meta_merge'(E0, E1, E) :-
%     integer(E0),
%     integer(E1), !,
%     E1 = E0,
%     E = E1.
% '@meta_merge'(E0, ?, E) :-
%     integer(E0), !,
%     E = E0.
% '@meta_merge'(?, E1, E) :-
%     integer(E1), !,
%     E = E1.
% '@meta_merge'(?, ?, ?).

remake_head(H0, H) :-
    H0 =.. [N|As0],
    phrase(map(variable, As0), As),
    H =.. [N|As].

variable(T) -->
    { variable(T) }, !,
    [T].
variable(_) --> [_].

meta_term(Ms, G, T) :-
    term_functor(G, PI),
    term_functor(T, PI),
    avlt_search(Ms, PI, M),
    M =.. [N|As0],
    G =.. [N|As1],
    T =.. [N|As2],
    list_map('@meta_term'(Ms), As0, As1, As2).

'@meta_term'(_Ms, M, A0, A) :-
    variable(A0), !,
    A = M.
'@meta_term'(Ms, M, A0, A) :-
    integer(M), !,
    meta_term(Ms, A0, A).
'@meta_term'(_Ms, ?, _A0, ?).

meta_equation(M, (_:-G), Eqs) :-
    phrase(meta_equation(M, G), Eqs).

meta_equation(Ms, G) -->
    {   term_functor(G, PI),
        avlt_search(Ms, PI, M),
        G =.. [N|Ts],
        M =.. [N|Ns],
        % phrase(map(zero_walk, Ns, Ts), Gs)
        phrase(map(walk, Ns, Ts), Gs)
    }, !,
    % { portray_clause(user_error, goals(G-Gs)) },
    map(iequation, Ns, Ts),
    map(meta_equation(Ms), Gs).
meta_equation(_, _) --> [].

zero_walk(N, T) -->
    { N == 0, nonvariable(T) }, !,
    [T].
zero_walk(_, _) --> [].

walk(M, T) -->
    {   nonvariable(M),
        integer(M),
        % M = 0,
        nonvariable(T)
    }, !,
    {
        T =.. [N|As0],
        list_length(As1, M),
        list_append(As0, As1, As),
        G =.. [N|As]
    },
    [G].
walk(_, _) --> [].

iequation(N, T) -->
    { nonvariable(N), integer(N), variable(T) }, !,
    [N=T].
iequation(_, _) --> [].

meta_walk(Ms, G) -->
    { term_functor(G, PI) },
    [PI],
    '@meta_walk'(Ms, PI-G).

'@meta_walk'(Ms, call/A-G0) -->
    {   A @> 0,
        G0 =.. [call|[F|As0]],
        nonvariable(F),
        F =.. [N|As1],
        list_append(As1, As0, As),
        G =.. [N|As]
    }, !,
    meta_walk(Ms, G).
'@meta_walk'(Ms, PI-G) -->
    {   avlt_search(Ms, PI, M),
        G =.. [N|Ts],
        M =.. [N|Ns],
        phrase(map(walk, Ns, Ts), Gs)
    }, !,
    map(meta_walk(Ms), Gs).
'@meta_walk'(_, _) --> [].

single(V, V-Vs) :-
    avlt_empty(Vs).

to_list(V-Vs0, V-Vs) :-
    avlt_list(in, lr, key, Vs0, Vs).

merge(PI-Vs0, G0, G) :-
    if_(avlt_member(G0, PI), avlt_search(G0, PI, Vs1), avlt_empty(Vs1)),
    avlt_merge(Vs0, Vs1, Vs),
    avlt_insert(PI, Vs, G0, G).
% merge(PI-Vs0, G0, G) :-
%     avlt_search(G0, PI, Vs1), !,
%     avlt_merge(Vs0, Vs1, Vs),
%     avlt_insert(PI, Vs, G0, G).
% merge(PI-Vs0, G0, G) :-
%     avlt_insert(PI, Vs0, G0, G).

meta_simplify(Ms0, Ms) :-
    avlt_element(in, lr, entry, Ms0, PI-M),
    M =.. [_|Ns],
    list_map(=(?), Ns), !,
    avlt_remove(PI, M, Ms0, Ms1),
    meta_simplify(Ms1, Ms).
meta_simplify(Ms, Ms).

meta_graph(Ms, Cs, VVss) :-
    phrase(map('@meta_graph'(Ms), Cs, VVss0), Vs0),
    list_map(single, Vs0, VVss1),
    list_append(VVss0, VVss1, VVss2),
    avlt_empty(VVss3), list_foldl(merge, VVss2, VVss3, VVss4),
    avlt_list(in, lr, entry, VVss4, VVss5),
    list_map(to_list, VVss5, VVss).

'@meta_graph'(Ms, (H:-G), PI-Vs) -->
    {   term_functor(H, PI),
        phrase(meta_walk(Ms, G), Vs0),
        avlt_empty(Vs1), list_foldl(insert0, Vs0, Vs1, Vs)
    },
    map(identity, Vs0).

'@meta_graph'(Ms, (H:-G), PI-Vs) :-
    term_functor(H, PI),
    phrase(meta_walk(Ms, G), Vs0),
    avlt_empty(Vs1), list_foldl(insert0, Vs0, Vs1, Vs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").
:- include("duodcg").


gen_call(N) --> gen_call(0, N).

gen_call(N0, N) -->
    { N0 == N }, !.
gen_call(N0, N) -->
    {   succ(N0, N1),
        list_length(As, N0),
        list_map(=(?), As),
        T =.. [call,N0|As]
    },
    [T],
    gen_call(N1, N).

expand_terms(Ts0, Ts) :-
    list_map('$term_expand', Ts0, Tss),
    list_append(Tss, Ts).

self0 :-
    % phrase(gen_call(8), Ms0),
    Ms0 = [],
    Ms1 = [
        call(0),call(1,?),call(2,?,?),call(3,?,?,?),call(4,?,?,?,?),call(5,?,?,?,?,?),call(6,?,?,?,?,?,?),call(7,?,?,?,?,?,?,?),call(8,?,?,?,?,?,?,?,?),
        ','(0,0),
        ;(0,0),
        ->(0,0),
        once(0),
        \+0,
        catch(0,?,0),
        execute_cleanup(0,0),
        call_nth(0,?),
        findall(?,0,?),
        findall(?,0,?,?), % ordines
        phrase(2,?),
        phrase(2,?,?),
        ','(2,2,?,?),
        ;(2,2,?,?),
        ->(2,2,?,?),
        {}(0,?,?),
        duophrase(4,?,?),
        duophrase(4,?,?,?,?),
        ','(4,4,?,?,?,?),
        ;(4,4,?,?,?,?),
        ->(4,4,?,?,?,?),
        {}(0,?,?,?,?),
        true
    ],
    list_append(Ms0, Ms1, Ms2),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    portray_clause(user_error, term_expanded),
    list_map(term_clause, Cs1, Cs),
    portray_clause(user_error, xref-begin),
    xref(Cs, Graph, Ms2, _Ms),
    portray_clause(user_error, xref-ended),
    % list_element(Graph, V-Vs),
    % portray_clause(user_output, ve(V,Vs)),
    portray_clause(user_output, graph(Graph)),
    false.

self :-
    Ms0 = [],
    Ms1 = [
        call(0),call(1,?),call(2,?,?),call(3,?,?,?),call(4,?,?,?,?),call(5,?,?,?,?,?),call(6,?,?,?,?,?,?),call(7,?,?,?,?,?,?,?),call(8,?,?,?,?,?,?,?,?),
        (0,0),','(1,1,?),','(2,2,?,?),','(4,4,?,?,?,?),
        (0->0),->(2,2,?,?),->(4,4,?,?,?,?),
        (0;0),;(1,1,?),;(2,2,?,?),;(4,4,?,?,?,?),
        \+0,
        '@avlt_fold'(?,4,?,?,?),'@avlt_fold'(?,4,?,?,?,?,?,?,?),avlt_fold(?,?,4,?,?,?),
        call_nth(0,?),
        catch(0,?,0),
        duophrase(4,?,?),
        duophrase(4,?,?,?,?),
        execute_cleanup(0,0),
        findall(?,0,?),findall(?,0,?,?),
        '@if'(?,0,0),if_(1,0,0),tfilter(2,?,?),tpartition(2,?,?,?),
        '@list_link'(2,?,?,?),list_any(1,?),list_chain(2,?),list_foldl(3,?,?,?),list_foldr(3,?,?,?),list_map(1,?),list_map(2,?,?),list_map(3,?,?,?),list_sorted(2,?,?),
        loader_map(3,?,?,?),map(3,?,?,?),map(4,?,?,?,?),
        once(0),
        phrase(2,?),phrase(2,?,?),
        {}(0,?,?),{}(0,?,?,?,?)
    ],
    list_append(Ms0, Ms1, Ms2),
    avlt_empty(Ms3),
    list_foldl(insert4, Ms2, Ms3, Ms),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    meta_graph(Ms, Cs, Graph),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("/tmp/xref").' | RUST_LOG=warn =time -p ordines -t halt -l xref -g self > /tmp/data.pl

clpb :-
    Ms0 = [
        (0,0),','(2,2,?,?),','(4,4,?,?,?,?),(0->0),->(2,2,?,?),->(4,4,?,?,?,?),
        :(?,0),:(?,1,?),:(?,2,?,?),:(?,3,?,?,?),:(?,4,?,?,?,?),:(?,5,?,?,?,?,?),:(?,6,?,?,?,?,?,?),:(?,7,?,?,?,?,?,?,?),
        (0;0),;(2,2,?,?),;(4,4,?,?,?,?),\+0,
        bdd_nodes(1,?,?),bdd_nodes_(1,?,?,?),
        call(0),call(1,?),call(2,?,?),call(3,?,?,?),call(4,?,?,?,?),call(5,?,?,?,?,?),call(6,?,?,?,?,?,?),call(7,?,?,?,?,?,?,?),
        call_cleanup(0,0),call_nth(0,?),catch(0,?,0),
        duophrase(4,?,?),duophrase(4,?,?,?,?),
        exclude(1,?,?),execute_cleanup(0,0),
        findall(?,0,?),findall(?,0,?,?),
        foldl(3,?,?,?),foldl(4,?,?,?,?),
        include(1,?,?),
        maplist(1,?),maplist(2,?,?),maplist(3,?,?,?),maplist(4,?,?,?,?),
        once(0),
        partition(1,?,?,?),partition(2,?,?,?,?),partition_(?,?,2,?,?,?,?),
        phrase(2,?),phrase(2,?,?),
        scc(?,2),scc_num(?,2,?),with_aux(1,?),
        {}(0,?,?),{}(0,?,?,?,?)
    ],
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    Ms = Ms0,
    meta_graph(Ms, Cs, Graph),
    % xref(Cs, Graph, Ms2, Ms),
    % list_element(Graph, V-Vs),
    % portray_clause(user_output, ve(V,Vs)),
    portray_clause(user_output, graph(Graph)),
    false.

clpz :-
    Ms0 = [
        ','(0,0),','(2,2,?,?),','(4,4,?,?,?,?),
        ->(0,0),->(2,2,?,?),->(4,4,?,?,?,?),
        ;(0,0),;(2,2,?,?),;(4,4,?,?,?,?), % +dcg+duodcg
        ','(1,1,?),;(1,1,?), % reif
        :(?,0),:(?,1,?),:(?,2,?,?),:(?,3,?,?,?),:(?,4,?,?,?,?),:(?,5,?,?,?,?,?),:(?,6,?,?,?,?,?,?),:(?,7,?,?,?,?,?,?,?),
        '@avlt_fold'(?,4,?,?,?),'@avlt_fold'(?,4,?,?,?,?,?,?,?),'@list_link'(2,?,?,?),\+0,avlt_fold(?,?,4,?,?,?),
        call(0),call(1,?),call(2,?,?),call(3,?,?,?),call(4,?,?,?,?),call(5,?,?,?,?,?),call(6,?,?,?,?,?,?),call(7,?,?,?,?,?,?,?),call(8,?,?,?,?,?,?,?,?),
        call_cleanup(0,0),call_nth(0,?),catch(0,?,0),
        chain(2,?),chain(2,?,?,?),chain_(?,2),contracting(?,0,?),
        duophrase(4,?,?),duophrase(4,?,?,?,?),exclude(1,?,?),
        execute_cleanup(0,0),findall(?,0,?),findall(?,0,?,?),
        fold_statement(3,?,?),foldl(2,?,?),foldl(3,?,?,?),foldl(4,?,?,?,?),foldl(5,?,?,?,?,?),foldr(2,?,?),
        freeze(?,0),if_(1,0,0),
        ignore(0),include(1,?,?),include_args1(1,?,?),
        list_any(1,?),list_chain(2,?),list_foldl(3,?,?,?),list_foldr(3,?,?,?),list_map(1,?),list_map(2,?,?),list_map(3,?,?,?),
        map(3,?,?,?),
        map_list_to_pair(2,?,?),map_list_to_pairs(2,?,?),maplist(1,?),maplist(2,?,?),maplist(3,?,?,?),maplist(4,?,?,?,?),
        must_succeed(0),once(0),override(1,?,?,?,?),partition(1,?,?,?),partition(2,?,?,?,?),partition_(?,?,2,?,?,?,?),
        phrase(2,?),phrase(2,?,?),
        predname(?,0),rev(3,?,?,?),scalar_product(?,?,2,?),scc(?,2),scc_num(?,2,?),sum(?,2,?),sum(?,?,?,2,?),
        unwrap_with(2,?,?),with_local_attributes(?,0,?),
        {}(0,?,?),
        {}(0,?,?,?,?)
    ],
    avlt_empty(Ms1),
    list_foldl(insert4, Ms0, Ms1, Ms),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    meta_graph(Ms, Cs, Graph),
    % xref(Cs, Graph, Ms2, Ms),
    % list_element(Graph, V-Vs),
    % portray_clause(user_output, ve(V,Vs)),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("env/ordines/z").' | RUST_LOG=warn =time -p ordines -t halt -l xref -l env/clp/operators -g clpz > data0.pl; mv data0.pl data.pl

z0 :-
    % phrase(gen_call(8), Ms0),
    Ms0 = [],
    Ms1 = [
        call(0),call(1,?),call(2,?,?),call(3,?,?,?),call(4,?,?,?,?),call(5,?,?,?,?,?),call(6,?,?,?,?,?,?),call(7,?,?,?,?,?,?,?),call(8,?,?,?,?,?,?,?,?),
        (0,0),
        (0;0),
        (0->0),
        once(0),
        \+0,
        catch(0,?,0),
        execute_cleanup(0,0),
        call_nth(0,?),
        findall(?,0,?),
        findall(?,0,?,?), % ordines
        :(?,0),
        :(?,1,?),
        :(?,2,?,?),
        :(?,3,?,?,?),
        :(?,4,?,?,?,?),
        :(?,5,?,?,?,?,?),
        :(?,6,?,?,?,?,?,?),
        :(?,7,?,?,?,?,?,?,?),
        call_cleanup(0,0),
        maplist(1,?),
        maplist(2,?,?),
        maplist(3,?,?,?),
        maplist(4,?,?,?,?),
        foldl(3,?,?,?),
        foldl(4,?,?,?,?),
        phrase(2,?),
        phrase(2,?,?),
        ','(2,2,?,?),
        ;(2,2,?,?),
        ->(2,2,?,?),
        {}(0,?,?),
        duophrase(4,?,?),
        duophrase(4,?,?,?,?),
        ','(4,4,?,?,?,?),
        ;(4,4,?,?,?,?),
        ->(4,4,?,?,?,?),
        {}(0,?,?,?,?),
        scc(?,2),
        scc_num(?,2,?),
        true
    ],
    list_append(Ms0, Ms1, Ms2),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    portray_clause(user_error, term_expanded),
    list_map(term_clause, Cs1, Cs),
    portray_clause(user_error, xref-begin),
    xref(Cs, Graph, Ms2, _Ms),
    portray_clause(user_error, xref-ended),
    % list_element(Graph, V-Vs),
    % portray_clause(user_output, ve(V,Vs)),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("env/ordines/z").' | RUST_LOG=warn =time -p ordines -t halt -l xref -l env/clp/operators -g z0 > data0.pl; mv data0.pl data.pl

z :-
    Ms0 = [],
    Ms1 = [
        (0,0),','(1,1,?),','(2,2,?,?),','(4,4,?,?,?,?),
        (0;0),;(1,1,?),;(2,2,?,?),;(4,4,?,?,?,?),
        (0->0),->(2,2,?,?),->(4,4,?,?,?,?),
        :(?,0),:(?,1,?),:(?,2,?,?),:(?,3,?,?,?),:(?,4,?,?,?,?),:(?,5,?,?,?,?,?),:(?,6,?,?,?,?,?,?),:(?,7,?,?,?,?,?,?,?),
        \+0,
        '@avlt_fold'(?,4,?,?,?),'@avlt_fold'(?,4,?,?,?,?,?,?,?),avlt_fold(?,?,4,?,?,?),
        call(0),call(1,?),call(2,?,?),call(3,?,?,?),call(4,?,?,?,?),call(5,?,?,?,?,?),call(6,?,?,?,?,?,?),call(7,?,?,?,?,?,?,?),call(8,?,?,?,?,?,?,?,?),
        call_cleanup(0,0),call_nth(0,?),catch(0,?,0),
        '@chain'(2,?,?),'@contract'(2,?,?,?),chain(2,?),contracting(?,0,?),
        duophrase(4,?,?),duophrase(4,?,?,?,?),{}(0,?,?,?,?),
        execute_cleanup(0,0),
        findall(?,0,?),findall(?,0,?,?),
        fold_statement(3,?,?),
        foldl(2,?,?),foldl(3,?,?,?),foldl(4,?,?,?,?),
        freeze(?,0),if_(1,0,0),
        ignore(0),
        exclude(1,?,?),include(1,?,?),include_args1(1,?,?),
        integer_if(?,0,0),
        '@list_link'(2,?,?,?),list_any(1,?),list_chain(2,?),list_foldl(3,?,?,?),list_foldr(3,?,?,?),list_map(1,?),list_map(2,?,?),list_map(3,?,?,?),
        foldl(5,?,?,?,?,?),map(3,?,?,?),rev(3,?,?,?),
        map_list_to_pair(2,?,?),map_list_to_pairs(2,?,?),
        maplist(1,?),maplist(2,?,?),maplist(3,?,?,?),maplist(4,?,?,?,?),
        must_succeed(0),
        once(0),
        override(1,?,?,?,?),partition(1,?,?,?),partition(2,?,?,?,?),partition_(?,?,2,?,?,?,?),
        phrase(2,?),phrase(2,?,?),{}(0,?,?),
        scalar_product(?,?,2,?),
        scc(?,2),scc_num(?,2,?),
        sum(?,2,?),sum(?,?,?,2,?),
        unwrap_with(2,?,?),with_local_attributes(?,0,?)
    ],
    list_append(Ms0, Ms1, Ms2),
    avlt_empty(Ms3),
    list_foldl(insert4, Ms2, Ms3, Ms),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    meta_graph(Ms, Cs, Graph),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("env/ordines/z").' | RUST_LOG=warn =time -p ordines -t halt -l xref -l env/clp/operators -g z > data0.pl; mv data0.pl data.pl

test :-
    % phrase(gen_call(8), Ms0),
    Ms0 = [],
    Ms1 = [
        call(0),call(1,?),call(2,?,?),call(3,?,?,?),call(4,?,?,?,?),call(5,?,?,?,?,?),call(6,?,?,?,?,?,?),call(7,?,?,?,?,?,?,?),call(8,?,?,?,?,?,?,?,?),
        (0,0),
        (0;0),
        (0->0),
        once(0),
        \+0,
        catch(0,?,0),
        execute_cleanup(0,0),
        call_nth(0,?),
        findall(?,0,?),
        findall(?,0,?,?), % ordines
        :(?,0),
        :(?,1,?),
        :(?,2,?,?),
        :(?,3,?,?,?),
        :(?,4,?,?,?,?),
        :(?,5,?,?,?,?,?),
        :(?,6,?,?,?,?,?,?),
        :(?,7,?,?,?,?,?,?,?),
        call_cleanup(0,0),
        maplist(1,?),
        maplist(2,?,?),
        maplist(3,?,?,?),
        maplist(4,?,?,?,?),
        foldl(3,?,?,?),
        foldl(4,?,?,?,?),
        phrase(2,?),
        phrase(2,?,?),
        ','(2,2,?,?),
        ;(2,2,?,?),
        ->(2,2,?,?),
        {}(0,?,?),
        duophrase(4,?,?),
        duophrase(4,?,?,?,?),
        ','(4,4,?,?,?,?),
        ;(4,4,?,?,?,?),
        ->(4,4,?,?,?,?),
        {}(0,?,?,?,?),
        scc(?,2),
        scc_num(?,2,?),
        true
    ],
    list_append(Ms0, Ms1, Ms2),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    portray_clause(user_error, term_expanded),
    list_map(term_clause, Cs1, Cs),
    portray_clause(user_error, xref-begin),
    xref(Cs, Graph, Ms2, _Ms),
    portray_clause(user_error, xref-ended),
    % list_element(Graph, V-Vs),
    % portray_clause(user_output, ve(V,Vs)),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("env/ordines/z").' | RUST_LOG=warn =time -p ordines -t halt -l xref -g test > /tmp/data.pl
test :-
    false,
    phrase(load_from_file("./small.pl"), Cs),
    portray_clause(user_error, clauses(Cs)),
    mi(Cs, foo(_, _, _, _), Eqs),
    portray_clause(user_output, eqs(Eqs)),
    false.
test :-
    false,
    phrase(load_from_file("clpz.pl"), Cs0),
    C0 = (trigger_prop(_)-->_),
    list_element(Cs0, C0),
    portray_clause(user_output, C0),
    expand_term(C0, C),
    portray_clause(user_output, C),
    false.
