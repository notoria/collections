:- library("dcg").
:- library("pio").
:- library("list").
:- include("iso").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Terms.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_from_chars(T, Options0, Cs0, Cs) :-
    '$list_reversed'(
        [variables(_),variable_names(_),singletons(_)|Options0],
        Options
    ),
    '$list_element'(Options, variables(Vs)),
    '$list_element'(Options, variable_names(VNs)),
    '$list_element'(Options, singletons(Ss)), !,
    '$read_term_from_chars'(T, Vs, VNs, Ss, Cs0, Cs).

terms(Cs, Ts) :-
    \+ '$term_ground'(Cs), !,
    throw(error(instantiation_error,terms/2)).
terms(Cs, Ts) :-
    '@terms'(Cs, Ts).

'@terms'(Cs, Ts) :-
    phrase(term_from_chars(T, []), Cs, Cs0), !,
    % writeq(T), nl,
    '@terms'(T, Ts, Ts0),
    terms(Cs0, Ts0).
'@terms'(_, []).

'@terms'(T, Ts, Ts0) :-
    '$term_variable'(T), !,
    Ts0 = Ts.
'@terms'((:-D), Ts, Ts0) :- !,
    '@term_directive'(D),
    Ts0 = Ts.
'@terms'((?-_), Ts, Ts0) :- !,
    Ts0 = Ts.
'@terms'(T, [T|Ts], Ts).

'@term_directive'(D) :-
    '$term_variable'(D), !,
    throw(error(instantiation_error,'@term_directive'/2)).
'@term_directive'(op(P,S,A)) :-
    !, '$put_operator'(P, S, A).
'@term_directive'(_).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graph Construction.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

graph(Ts, VVs) :-
    list_map('@term', Ts, Ss0),
    '$terms_sorted'(@<, Ss0, Ss1),
    phrase(merge(Ss1), VVs).

merge([]) --> [].
merge([s(PI,PIs0,PIs1),s(PI,PIs1,PIs)|Ss]) -->
    !,
    merge([s(PI,PIs0,PIs)|Ss]).
merge([s(PI,PIs0,[])|Ss]) -->
    [PI-PIs],
    { '$terms_sorted'(@<, PIs0, PIs) },
    merge(Ss).

'@term'(T, _) :-
    '$term_variable'(T), !,
    throw(error(instantiation_error,_)).
'@term'((H:-B), s(N/A,PIs0,PIs)) :-
    !,
    '$term_functor'(H, N, A),
    findall(
        N0/A0,
        (   term_descendants(?-(B), Ts),
            list_element(Ts, T),
            '$term_nonvariable'(T),
            \+ '$integer'(T),
            '$term_functor'(T, N0, A0)
        ),
        PIs0,
        PIs
    ).
'@term'((H-->B), S) :-
    !,
    % writeq((H-->B)), nl,
    dcg_rule((H-->B), T),
    '@term'(T, S).
'@term'(T, s(N/A,PIs,PIs)) :-
    '$term_functor'(T, N, A).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graph Manipulation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

graph_vertices(VVs, Vs) :-
    findall(V, (list_element(VVs, V0-Vs0), list_element([V0|Vs0], V)), Vs0),
    '$terms_sorted'(@<, Vs0, Vs).

graph_extend(VVs0, VVs) :-
    findall(V-[], (list_element(VVs0, V0-Vs0), list_element([V0|Vs0], V)), VVs1),
    % list_append(VVs0, VVs1, VVs2),
    % list_sorted(VVs2, VVs3),
    graph_merge(VVs0, VVs1, VVs).

graph_merge(VVs0, VVs1, VVs) :-
    '@graph_merge'(VVs0, VVs1, VVs).

'@graph_merge'([], VVs, VVs).
'@graph_merge'([V0-Vs0|VVs0], VVs1, [V-Vs|VVs]) :-
    list_select(V0-Vs1, VVs1, VVs2), !,
    list_append(Vs0, Vs1, Vs2),
    '$terms_sorted'(@<, Vs2, Vs),
    V = V0,
    '@graph_merge'(VVs0, VVs2, VVs).
'@graph_merge'([V-Vs|VVs0], VVs1, [V-Vs|VVs]) :-
    '@graph_merge'(VVs0, VVs1, VVs).

graph_filter(Ws, [], []).
graph_filter(Ws, [V-_|VVs0], VVs) :-
    list_element(Ws, V), !,
    graph_filter(Ws, VVs0, VVs).
graph_filter(Ws, [V-Vs0|VVs0], [V-Vs|VVs]) :-
    list_append(Ws, Vs0, Vs2),
    list_uniques(Vs2, Vs3),
    list_append(Ws, Vs, Vs3),
    graph_filter(Ws, VVs0, VVs).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DOT.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("avlt").

dot(VVs) -->
    { avlt_empty(Is0), list_foldl('@dot_index', VVs, s(0,Is0), s(_,Is)) },
    "digraph {\n", map('@dot'(Is), VVs), "}\n".

'@dot_index'(V-_, s(I0,Is0), s(I,Is)) :-
    avlt_search(Is0, V, _), !,
    I = I0,
    Is = Is0.
'@dot_index'(V-_, s(I0,Is0), s(I,Is)) :-
    avlt_insert(V, I0, Is0, Is),
    succ(I0, I).

'@dot_vertex'(Is, V) -->
    { avlt_search(Is, V, I), '$integer_chars'(I, Cs) },
    map(identity, Cs).

'@dot_edge'(Is, V0, V) -->
    "  ", '@dot_vertex'(Is, V0), " -> ", '@dot_vertex'(Is, V), ";\n".

'@dot_label'(V) -->
    { write_to_chars(V, [ops(true)], Cs) },
    "label=\"", map(identity, Cs), "\"".

'@dot'(Is, V-Vs) -->
    "  ", '@dot_vertex'(Is, V), " [", '@dot_label'(V), "];\n",
    map('@dot_edge'(Is, V), Vs).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

dep_test(one) :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/clpz.pl"),
    phrase_from_file(map(identity, Cs0), [type(text)], "/tmp/tmp.pl"),
    !,
    % list_map(put_char(user_output), Cs0), nl,
    phrase(term_from_chars(T, []), Cs0, Cs),
    writeq(T), nl, '$flush_stream'(user_output),
    once(list_append(Ds0, Cs, Cs0)),
    list_map(put_char(user_output), Ds0), nl,
    list_map(put_char(user_output), Cs), nl.
dep_test(all) :-
    phrase_from_file(map(identity, Cs), [type(text)], "/tmp/clpz.pl"),
    !,
    terms(Cs, Ts),
    list_element(Ts, T),
    writeq(T), nl,
    false.
dep_test(graph0) :-
    % phrase_from_file(map(identity, Cs), [type(text)], "/tmp/clpz.pl"),
    phrase_from_file(map(identity, Cs), [type(text)], "/tmp/tmp.pl"),
    !,
    terms(Cs, Ts),
    graph(Ts, VVs),
    list_element(VVs, T),
    writeq(T), nl,
    false.
dep_test(graph1) :-
    phrase_from_file(map(identity, Cs), [type(text)], "/tmp/clpz.pl"),
    % phrase_from_file(map(identity, Cs), [type(text)], "/tmp/tmp.pl"),
    !,
    terms(Cs, Ts),
    graph(Ts, VVs0),
    BadVertices = [(',')/2, true/0, false/0, throw/1, (;)/2, (->)/2, (:)/2,
        (=)/2],
    list_map(arg0(0), VVs0, Us0),
    graph_vertices(VVs0, Vs0),
        % list_foldl(call, [list_append(Us0),list_uniques,swap(list_append(Us0)),list_append(BadVertices)], Vs0, Ws),
        list_append(Us0, Vs0, Ws0),
        list_uniques(Ws0, Ws1),
        list_append(Us0, Ws, Ws1),
        % list_append(BadVertices, Ws2, Ws),
    graph_filter([(:)/2,must_be/2|Ws], VVs0, VVs1),
    graph_extend(VVs1, VVs),
    phrase(dot(VVs), Ds),
    list_map(put_char(user_output), Ds).

