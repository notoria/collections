:- library("dcg").
:- library("avlt").
:- library("list").
:- library("reif").
:- include("loader").
:- op(950, fx, *). *(_). goal_expansion(*_, true).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% xref_identity(E) --> [E].

xref_map(_G__1, []) --> [].
xref_map(G__1, [E|Es]) --> call(G__1, E), xref_map(G__1, Es).

xref_map(_G__2, [], []) --> [].
xref_map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), xref_map(G__2, Es0, Es).


% tfilter(_G_2, [], []).
% tfilter(G_2, [E|Es], Fs0) :-
%     if_(call(G_2, E), [E|Fs] = Fs0, Fs = Fs0),
%     tfilter(G_2, Es, Fs).
% 
% tpartition(_G_2, [], [], []).
% tpartition(G_2, [E|Es], Fs0, Gs0) :-
%     if_(call(G_2, E), [E|Fs]-Gs = Fs0-Gs0, Fs-[E|Gs] = Fs0-Gs0),
%     tpartition(G_2, Es, Fs, Gs).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Cross-referencer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

clause_indicator((H:-_), N/A) :-
    term_functor(H, N/A),
    atom(N).

'@clauses_predicates'(C, Ps0, Ps) :-
    clause_indicator(C, PI),
    if_(avlt_member(Ps0, PI), avlt_search(Ps0, PI, Cs0), Cs0 = []),
    list_append(Cs0, [C], Cs),
    avlt_insert(PI, Cs, Ps0, Ps).

clauses_predicates(Cs, Ps) :-
    avlt_empty(Ps0),
    list_foldl('@clauses_predicates', Cs, Ps0, Ps).

'@xref_ltree0'(PI, M, Ms, Ms) :-
    avlt_search(Ms, PI, M).

'@xref_ltree'(M, Ms0, Ms) :-
    term_functor(M, PI),
    if_(avlt_member(Ms0, PI),
        % (avlt_search(Ms0, PI, M), Ms = Ms0),
        '@xref_ltree0'(PI, M, Ms0, Ms),
        avlt_insert(PI, M, Ms0, Ms)
    ).

% Conversion from list to tree
xref_ltree(Ms0, Ms) :-
    avlt_empty(Ms1),
    list_foldl('@xref_ltree', Ms0, Ms1, Ms).

xref_fterm(PI, T) :-
    term_functor(T, PI).

'@xref_unset0'(T) -->
    { variable(T) }, !,
    [T].
'@xref_unset0'(_) --> [_].

% Unset nonvariable
xref_unset0(H, M) :-
    H =.. [N|As0],
    phrase(xref_map('@xref_unset0', As0), As),
    M =.. [N|As].

'@xref_unset1'(T) -->
    { nonvariable(T) }, !,
    [T].
'@xref_unset1'(_) --> [_].

% Unset variable
xref_unset1(H, M) :-
    H =.. [N|As0],
    phrase(xref_map('@xref_unset1', As0), As),
    M =.. [N|As].

% Goal walk
xref_zwalk(M, T) -->
    { M == 0, nonvariable(T) }, !,
    [T].
xref_zwalk(_, _) --> [].

% Closure walk
xref_gwalk(M, T) -->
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
xref_gwalk(_, _) --> [].

'@xref_equation'(N, T) -->
    { nonvariable(N), integer(N), variable(T) }, !,
    [N=T].
'@xref_equation'(_, _) --> [].

xref_equation(Ms, G) -->
    {   term_functor(G, PI),
        avlt_search(Ms, PI, M),
        G =.. [N|Ts],
        M =.. [N|Ns],
        % phrase(xref_map(xref_zwalk, Ns, Ts), Gs)
        phrase(xref_map(xref_gwalk, Ns, Ts), Gs)
    }, !,
    % { portray_clause(user_error, goals(G-Gs)) },
    xref_map('@xref_equation', Ns, Ts),
    xref_map(xref_equation(Ms), Gs).
xref_equation(_, _) --> [].

xref_inference(Ms, C, _, T) :-
    clause_indicator(C, PI),
    avlt_search(Ms, PI, M0),
    copy(C, (H1:-G1)),
    Eqs = [_|_],
    phrase(xref_equation(Ms, G1), Eqs),
    xref_unset0(H1, M1),
    list_map(call, Eqs),
    xref_unset1(M1, M),
    % portray_clause(user_error, xref_inference(PI,G1,Eqs,M0,M)),
    \+ subsumes(M, M0), !,
    T = true,
    portray_clause(user_error, xref_inference(M0,M)),
    M0 = M.
xref_inference(_, _, T, T).

xref_inference(Ms, Cs) :-
    if_(list_foldl(xref_inference(Ms), Cs, false),
        xref_inference(Ms, Cs),
        true
    ).

xref_simplify(Ms0, Ms) :-
    avlt_element(in, lr, entry, Ms0, PI-M),
    M =.. [_|Ns],
    list_map(variable, Ns), !,
    avlt_remove(PI, M, Ms0, Ms1),
    xref_simplify(Ms1, Ms).
xref_simplify(Ms, Ms).

xref_meta(Cs, Ms0, Ms) :-
    clauses_predicates(Cs, Ps),
    avlt_list(in, lr, key, Ps, PIs),
    % portray_clause(user_error, PIs),
    list_map(xref_fterm, PIs, Ms1),
    list_foldl('@xref_ltree', Ms1, Ms0, Ms2),
    % avlt_list(in, lr, value, Ms2, _Ms2), portray_clause(user_error, xref(_Ms2)),
    xref_inference(Ms2, Cs),
    xref_simplify(Ms2, Ms).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graph.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

'@xref_twalk'(_, call/A, G0) -->
    {   A @> 0,
        G0 =.. [call|[F|As0]],
        nonvariable(F),
        F =.. [N|As1],
        atom(N),
        !,
        list_append(As1, As0, As),
        G =.. [N|As]
    },
    [G].
'@xref_twalk'(Ms, PI, G) -->
    {   avlt_search(Ms, PI, M),
        !,
        G =.. [N|Ts],
        M =.. [N|Ns]
    },
    xref_map(xref_gwalk, Ns, Ts).
'@xref_twalk'(_, _, _) --> [].

% Tree walk
xref_twalk(Ms, G) -->
    { term_functor(G, PI) },
    [PI],
    { phrase('@xref_twalk'(Ms, PI, G), Gs) },
    xref_map(xref_twalk(Ms), Gs).

'@@xref_graph00'(V, S0, S) :-
    avlt_empty(Vs),
    if_(avlt_member(S0, V), S = S0, avlt_insert(V, Vs, S0, S)).

'@@xref_graph01'(V, Vs0, Vs) :-
    avlt_insert(V, [], Vs0, Vs).

'@xref_graph0'(Ms, (H:-G), S0, S) :-
    term_functor(H, V),
    phrase(xref_twalk(Ms, G), Vs0),
    list_foldl('@@xref_graph00', [V|Vs0], S0, S1),
    avlt_search(S1, V, Vs1),
    list_foldl('@@xref_graph01', Vs0, Vs1, Vs),
    avlt_insert(V, Vs, S1, S).
    %list_foldl('@@xref_graph00', Vs0, S0, S1),
    %if_(avlt_member(S1, V), avlt_search(S1, V, Vs1), avlt_empty(Vs1)),
    %list_foldl('@@xref_graph01', Vs0, Vs1, Vs),
    %avlt_insert(V, Vs, S1, S).

'@xref_graph1'(V, Vs0, [V-Vs|S], S) :-
    avlt_list(in, lr, key, Vs0, Vs).

% '@xref_graph1'(V-Vs0, V-Vs) :-
%     avlt_list(in, lr, key, Vs0, Vs).

xref_graph(Ms, Cs, G) :-
    avlt_empty(G0),
    list_foldl('@xref_graph0'(Ms), Cs, G0, G1),
    avlt_fold(in, lr, '@xref_graph1', G1, G, []).
    % avlt_list(in, lr, entry, G1, G2),
    % list_map('@xref_graph1', G2, G).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").
%:- include("duodcg").


gen_call(N) --> gen_call(0, N).

gen_call(N0, N) -->
    { N0 == N }, !.
gen_call(N0, N) -->
    {   succ(N0, N1),
        list_length(As, N0),
        % list_map(=(?), As),
        T =.. [call,N0|As]
    },
    [T],
    gen_call(N1, N).

term_clause(T, C) :-
    term_functor(T, N/A),
    atom(N),
    if_(N/A = (:-)/2, C = T, C = (T:-true)).

expand_terms(Ts0, Ts) :-
    list_map('$term_expand', Ts0, Tss),
    list_append(Tss, Ts).

self0 :-
    % phrase(gen_call(8), Ms0),
    Ms0 = [],
    Ms1 = [
        call(0),call(1,_),call(2,_,_),call(3,_,_,_),call(4,_,_,_,_),call(5,_,_,_,_,_),call(6,_,_,_,_,_,_),call(7,_,_,_,_,_,_,_),call(8,_,_,_,_,_,_,_,_),
        ','(0,0),
        ;(0,0),
        ->(0,0),
        once(0),
        \+0,
        catch(0,_,0),
        execute_cleanup(0,0),
        call_nth(0,_),
        findall(_,0,_),
        findall(_,0,_,_), % ordines
        phrase(2,_),
        phrase(2,_,_),
        ','(2,2,_,_),
        ;(2,2,_,_),
        ->(2,2,_,_),
        {}(0,_,_),
        true
    ],
    list_append(Ms0, Ms1, Ms2),
    xref_ltree(Ms2, Ms3),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    portray_clause(user_error, term_expanded),
    list_map(term_clause, Cs1, Cs),
    portray_clause(user_error, xref-begin),
    xref_meta(Cs, Ms3, Ms),
    avlt_list(in, lr, value, Ms, _Ms), portray_clause(user_error, meta(_Ms)),
    xref_graph(Ms, Cs, Graph),
    portray_clause(user_error, xref-ended),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("xref").' | RUST_LOG=warn ordines -t halt -l xref -g self0 > /dev/null

self :-
    Ms0 = [],
    Ms1 = [
        (0,0),','(1,1,_),','(2,2,_,_),
        (0->0),->(2,2,_,_),
        (0;0),;(1,1,_),;(2,2,_,_),
        \+0,
        '@avlt_fold'(_,4,_,_,_),'@avlt_fold'(_,4,_,_,_,_,_,_,_),avlt_fold(_,_,4,_,_,_),
        call(0),call(1,_),call(2,_,_),call(3,_,_,_),call(4,_,_,_,_),call(5,_,_,_,_,_),call(6,_,_,_,_,_,_),call(7,_,_,_,_,_,_,_),call(8,_,_,_,_,_,_,_,_),
        call_nth(0,_),
        catch(0,_,0),
        execute_cleanup(0,0),
        findall(_,0,_),findall(_,0,_,_),
        '@if'(_,0,0),if_(1,0,0),
        '@list_link'(2,_,_,_),list_any(1,_),list_chain(2,_),list_foldl(3,_,_,_),list_foldr(3,_,_,_),list_map(1,_),list_map(2,_,_),list_map(3,_,_,_),list_sorted(2,_,_),
        loader_map(3,_,_,_),
        once(0),
        phrase(2,_),phrase(2,_,_),
        xref_map(3,_,_,_),xref_map(4,_,_,_,_),
        {}(0,_,_)
    ],
    list_append(Ms0, Ms1, Ms2),
    xref_ltree(Ms2, Ms),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    xref_graph(Ms, Cs, Graph),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("/tmp/xref").' | RUST_LOG=warn =time -p ordines -t halt -l xref -g self > /tmp/data.pl

clpb :-
    Ms0 = [
        (0,0),','(2,2,_,_),','(4,4,_,_,_,_),(0->0),->(2,2,_,_),->(4,4,_,_,_,_),
        :(_,0),:(_,1,_),:(_,2,_,_),:(_,3,_,_,_),:(_,4,_,_,_,_),:(_,5,_,_,_,_,_),:(_,6,_,_,_,_,_,_),:(_,7,_,_,_,_,_,_,_),
        (0;0),;(2,2,_,_),;(4,4,_,_,_,_),\+0,
        bdd_nodes(1,_,_),bdd_nodes_(1,_,_,_),
        call(0),call(1,_),call(2,_,_),call(3,_,_,_),call(4,_,_,_,_),call(5,_,_,_,_,_),call(6,_,_,_,_,_,_),call(7,_,_,_,_,_,_,_),
        call_cleanup(0,0),call_nth(0,_),catch(0,_,0),
        duophrase(4,_,_),duophrase(4,_,_,_,_),
        exclude(1,_,_),execute_cleanup(0,0),
        findall(_,0,_),findall(_,0,_,_),
        foldl(3,_,_,_),foldl(4,_,_,_,_),
        include(1,_,_),
        maplist(1,_),maplist(2,_,_),maplist(3,_,_,_),maplist(4,_,_,_,_),
        once(0),
        partition(1,_,_,_),partition(2,_,_,_,_),partition_(_,_,2,_,_,_,_),
        phrase(2,_),phrase(2,_,_),
        scc(_,2),scc_num(_,2,_),with_aux(1,_),
        {}(0,_,_),{}(0,_,_,_,_)
    ],
    xref_ltree(Ms0, Ms1),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    xref_meta(Cs, Ms1, Ms),
    avlt_list(in, lr, value, Ms, _Ms), portray_clause(user_error, meta(_Ms)),
    % Ms = Ms1,
    xref_graph(Ms, Cs, Graph),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("env/clpb").' | RUST_LOG=warn =time -p ordines -t halt -l xref -l operators.pl -g clpb > /tmp/data.pl

clpz :-
    Ms0 = [
        ','(0,0),','(2,2,_,_),','(4,4,_,_,_,_),
        ->(0,0),->(2,2,_,_),->(4,4,_,_,_,_),
        ;(0,0),;(2,2,_,_),;(4,4,_,_,_,_), % +dcg+duodcg
        ','(1,1,_),;(1,1,_), % reif
        :(_,0),:(_,1,_),:(_,2,_,_),:(_,3,_,_,_),:(_,4,_,_,_,_),:(_,5,_,_,_,_,_),:(_,6,_,_,_,_,_,_),:(_,7,_,_,_,_,_,_,_),
        \+0,
        call(0),call(1,_),call(2,_,_),call(3,_,_,_),call(4,_,_,_,_),call(5,_,_,_,_,_),call(6,_,_,_,_,_,_),call(7,_,_,_,_,_,_,_),call(8,_,_,_,_,_,_,_,_),
        call_cleanup(0,0),call_nth(0,_),catch(0,_,0),
        chain(2,_),chain(2,_,_,_),chain_(_,2),contracting(_,0,_),
        duophrase(4,_,_),duophrase(4,_,_,_,_),exclude(1,_,_),
        findall(_,0,_),findall(_,0,_,_),
        fold_statement(3,_,_),foldl(2,_,_),foldl(3,_,_,_),foldl(4,_,_,_,_),foldl(5,_,_,_,_,_),foldr(2,_,_),
        freeze(_,0),if_(1,0,0),
        ignore(0),include(1,_,_),include_args1(1,_,_),
        map_list_to_pair(2,_,_),map_list_to_pairs(2,_,_),maplist(1,_),maplist(2,_,_),maplist(3,_,_,_),maplist(4,_,_,_,_),
        must_succeed(0),once(0),override(1,_,_,_,_),partition(1,_,_,_),partition(2,_,_,_,_),partition_(_,_,2,_,_,_,_),
        phrase(2,_),phrase(2,_,_),
        scalar_product(_,_,2,_),scc(_,2),scc_num(_,2,_),sum(_,2,_),sum(_,_,_,2,_),
        unwrap_with(2,_,_),with_local_attributes(_,0,_),
        {}(0,_,_),
        {}(0,_,_,_,_)
    ],
    xref_ltree(Ms0, Ms1),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    xref_meta(Cs, Ms1, Ms),
    avlt_list(in, lr, value, Ms, _Ms), portray_clause(user_error, meta(_Ms)),
    % Ms = Ms1,
    xref_graph(Ms, Cs, Graph),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("origin/clpz").' | RUST_LOG=warn =time -p ordines -t halt -l xref -l operators -g clpz > /tmp/data.pl

z0 :-
    % phrase(gen_call(8), Ms0),
    Ms0 = [],
    Ms1 = [
        call(0),call(1,_),call(2,_,_),call(3,_,_,_),call(4,_,_,_,_),call(5,_,_,_,_,_),call(6,_,_,_,_,_,_),call(7,_,_,_,_,_,_,_),call(8,_,_,_,_,_,_,_,_),
        (0,0),
        (0;0),
        (0->0),
        once(0),
        \+0,
        catch(0,_,0),
        execute_cleanup(0,0),
        call_nth(0,_),
        findall(_,0,_),
        findall(_,0,_,_), % ordines
        :(_,0),
        :(_,1,_),
        :(_,2,_,_),
        :(_,3,_,_,_),
        :(_,4,_,_,_,_),
        :(_,5,_,_,_,_,_),
        :(_,6,_,_,_,_,_,_),
        :(_,7,_,_,_,_,_,_,_),
        call_cleanup(0,0),
        maplist(1,_),
        maplist(2,_,_),
        maplist(3,_,_,_),
        maplist(4,_,_,_,_),
        foldl(3,_,_,_),
        foldl(4,_,_,_,_),
        phrase(2,_),
        phrase(2,_,_),
        ','(2,2,_,_),
        ;(2,2,_,_),
        ->(2,2,_,_),
        {}(0,_,_),
        duophrase(4,_,_),
        duophrase(4,_,_,_,_),
        ','(4,4,_,_,_,_),
        ;(4,4,_,_,_,_),
        ->(4,4,_,_,_,_),
        {}(0,_,_,_,_),
        scc(_,2),
        scc_num(_,2,_),
        true
    ],
    list_append(Ms0, Ms1, Ms2),
    xref_ltree(Ms2, Ms3),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    portray_clause(user_error, term_expanded),
    list_map(term_clause, Cs1, Cs),
    portray_clause(user_error, xref-begin),
    xref_meta(Cs, Ms3, Ms),
    avlt_list(in, lr, value, Ms, _Ms), portray_clause(user_error, meta(_Ms)),
    xref_graph(Ms, Cs, Graph),
    portray_clause(user_error, xref-ended),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("env/ordines/z").' | RUST_LOG=warn =time -p ordines -t halt -l xref -l duodcg -l env/clp/operators -g z0 > data0.pl; mv data0.pl data.pl

z :-
    Ms0 = [],
    Ms1 = [
        (0,0),','(1,1,_),','(2,2,_,_),','(4,4,_,_,_,_),
        (0;0),;(1,1,_),;(2,2,_,_),;(4,4,_,_,_,_),
        (0->0),->(2,2,_,_),->(4,4,_,_,_,_),
        :(_,0),:(_,1,_),:(_,2,_,_),:(_,3,_,_,_),:(_,4,_,_,_,_),:(_,5,_,_,_,_,_),:(_,6,_,_,_,_,_,_),:(_,7,_,_,_,_,_,_,_),
        \+0,
        '@avlt_fold'(_,4,_,_,_),'@avlt_fold'(_,4,_,_,_,_,_,_,_),avlt_fold(_,_,4,_,_,_),
        call(0),call(1,_),call(2,_,_),call(3,_,_,_),call(4,_,_,_,_),call(5,_,_,_,_,_),call(6,_,_,_,_,_,_),call(7,_,_,_,_,_,_,_),call(8,_,_,_,_,_,_,_,_),
        call_cleanup(0,0),call_nth(0,_),catch(0,_,0),
        '@chain'(2,_,_),'@contract'(2,_,_,_),chain(2,_),contracting(_,0,_),
        duophrase(4,_,_),duophrase(4,_,_,_,_),{}(0,_,_,_,_),
        execute_cleanup(0,0),
        findall(_,0,_),findall(_,0,_,_),
        fold_statement(3,_,_),
        foldl(2,_,_),foldl(3,_,_,_),foldl(4,_,_,_,_),
        freeze(_,0),if_(1,0,0),
        ignore(0),
        exclude(1,_,_),include(1,_,_),include_args1(1,_,_),
        integer_if(_,0,0),
        '@list_link'(2,_,_,_),list_any(1,_),list_chain(2,_),list_foldl(3,_,_,_),list_foldr(3,_,_,_),list_map(1,_),list_map(2,_,_),list_map(3,_,_,_),
        foldl(5,_,_,_,_,_),map(3,_,_,_),rev(3,_,_,_),
        map_list_to_pair(2,_,_),map_list_to_pairs(2,_,_),
        maplist(1,_),maplist(2,_,_),maplist(3,_,_,_),maplist(4,_,_,_,_),
        must_succeed(0),
        once(0),
        override(1,_,_,_,_),partition(1,_,_,_),partition(2,_,_,_,_),partition_(_,_,2,_,_,_,_),
        phrase(2,_),phrase(2,_,_),{}(0,_,_),
        scalar_product(_,_,2,_),
        scc(_,2),scc_num(_,2,_),
        sum(_,2,_),sum(_,_,_,2,_),
        unwrap_with(2,_,_),with_local_attributes(_,0,_)
    ],
    list_append(Ms0, Ms1, Ms2),
    xref_ltree(Ms2, Ms),
    % avlt_empty(Ms3), list_foldl(insert4, Ms2, Ms3, Ms),
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(term_clause, Cs1, Cs),
    xref_graph(Ms, Cs, Graph),
    portray_clause(user_output, graph(Graph)),
    false.
% echo ':- include("env/ordines/z").' | RUST_LOG=warn =time -p ordines -t halt -l xref -l duodcg -l env/clp/operators -g z > data0.pl; mv data0.pl data.pl
