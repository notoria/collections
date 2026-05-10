:- module(dep, []).

% TODO: Polish this tool.

:- use_module(library(debug)).
:- use_module(library(charsio), [char_type/2, read_term_from_chars/2]).
:- use_module(library(dcgs), [phrase/2,phrase/3]).
:- use_module(library(dif)).
:- use_module(library(lists)).
:- use_module(library(reif)).

state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

end_with_period(".") --> ['.', C], { \+ char_type(C, graphic_token) }.
end_with_period([S|Ss]) --> [S], end_with_period(Ss).
end_with_period(".") --> ".".

% Greedy.
ws --> [S], { member(S, " \n\t") }, !, ws.
ws --> [].

% Greedy.
skip_comment --> "%", ..., "\n", !, ws, skip_comment.
skip_comment --> "/*", ..., "*/", !, ws, skip_comment.
skip_comment --> "".

... --> [].
... --> [_], ... .

:- use_module(library(format)).
:- use_module(library(lists)).

skip --> ws, skip_comment, ws.

ast([]) --> [].
ast([Cl|Cls]) --> end_with_period(Ss),
    {   catch(read_term_from_chars(Ss, Cl), E, false),
        (   nonvar(E) ->
            write([E, Ss]), nl,
            writeq(Ss), nl,
            false
        ;   true
        ),
        (   functor(Cl, (:-), 1) ->
            Cl =.. [_, F],
            (   functor(F, op, 3) ->
                call(F)
            ;   functor(F, use_module, 1) ->
                call(F)
            ;   true
            )
        ;   true
        )
    },
    skip, !,
    ast(Cls).

is_clause(Cl) :- nonvar(Cl), functor(Cl, (:-), 2).
is_dcgs(Cl) :- nonvar(Cl), functor(Cl, (-->), 2).
is_target(Cl, T) :-
    (   is_clause(Cl) -> T = true
    ;   is_dcgs(Cl) -> T = true
    ;   T = false % Not right
    ).
is_not_directive(Cl, T) :-
    (   var(Cl) -> T = false % Not right
    ;   functor(Cl, (:-), 1) -> T = false
    ;   T = true
    ).

graph --> state(s([], _)).
graph --> state(S0, S),
    {   s([Cl|Cls], Stack0) = S0,
        (   Cl =.. [H, L, R],
            (   H = (:-) ->
                functor(L, F, N0),
                (   F = (:), N0 =:= 2, L =.. [:, L0, R0], nonvar(R0) ->
                    functor(R0, F1, N1),
                    PI = (L0:F1)/N1
                ;   PI = F/N0
                ),
                Type = (/)
            ;   H = (-->) ->
                functor(L, F, N0),
                PI = F//N0,
                Type = (//)
            ;   current_op(_, _, H) -> false
            ;   writeq(H), nl, false
            ), !,
            phrase(dep, [s([R], [], Type)], [s([], Deps0, _)])
        ;   functor(Cl, A, N),
            PI = A/N,
            Deps0 = []
        ),
        (   select(PI-Deps1, Stack0, Stack1) ->
            append(Deps0, Deps1, Deps2)
        ;   Stack1 = Stack0,
            Deps2 = Deps0
        ),
        (   Deps2 = [_|_] ->
            setof(D, member(D, Deps2), Deps)
        ;   Deps = Deps2
        ),
        S = s(Cls, [PI-Deps|Stack1])
    },
    graph.

dep --> state(s([], _, _)), !.
dep --> skip_variable, !, dep.
dep --> compound_term, dep.

skip_variable --> state(S0, S),
    {   s([V|Fs], Stack, Type) = S0,
        var(V),
        S = s(Fs, Stack, Type)
    }.
compound_term --> state(S0, S),
    {   s([C|Fs0], Stack0, Type0) = S0,
        nonvar(C),
        functor(C, A, N),
        PI =.. [Type0, A, N],
        (   N = 0 ->
            Stack1 = [PI|Stack0]
        ;   (   Type0 = (/) ->
                C =.. [A|Fs1],
                (   A = phrase, (N = 2 -> true ; N = 3) ->
                    Fs1 = [F|_],
                    Fs2 = [F],
                    Type = (//)
                ;   Fs2 = Fs1,
                    Type = (/)
                ),
                phrase(dep, [s(Fs2, [PI|Stack0], Type)], [s(_, Stack1, _)])
            ;   Type0 = (//) ->
                (   A = {} ->
                    Type = (/)
                ;   Type = (//)
                ),
                C =.. [A|Fs2],
                phrase(dep, [s(Fs2, [PI|Stack0], Type)], [s(_, Stack1, _)])
                % Stack1 = [PI|Stack0]
            )
        /*
        ;   functor(C, A, N),
            (   member(A, [append, maplist]) -> false
            ;   true
            ),
            writeq(C), nl,
            catch(once(C), E, (writeq(E), nl, false))
        % */
        ),
        S = s(Fs0, Stack1, Type0)
    }.

header(Graph) --> "digraph clause_dependencies {\n", graph_txt(Graph, Graph), "}".

graph_txt([], _) --> [].
graph_txt([N-V-Es|Graph], Graph0) -->
    format_("    ", []),
    format_("~q [label=\"~q\"];\n", [N, V]),
    vertex_txt(Es, N, Graph0),
    graph_txt(Graph, Graph0).

vertex_txt([], _, _) --> [].
vertex_txt([E|Es], NV, Graph0) -->
    (   { member(N-E-_, Graph0) } ->
        format_("    ", []),
        format_("~q -> ~q;\n", [NV, N])
    ;   []
    ),
    vertex_txt(Es, NV, Graph0).

index(_) --> state(s([], _)).
index(N0) -->
    state(s([V-Es|Graph0], Graph1), s(Graph0, [N0-V-Es|Graph1])),
    { N is N0 + 1 },
    index(N).

filter_vertex(Ls, V-_, Truth) :-
    (   maplist(dif(V), Ls) -> Truth = true
    ;   Truth = false
    ).

extract_subgraph(Vs, Graph0, Graph) :-
    extract_subgraph_(Vs, Graph0, [], Graph).

extract_subgraph_([], _, Graph, Graph).
extract_subgraph_([V|Vs], Graph0, Graph1, Graph) :-
    % TODO: Test this.
    if_(filter_vertex(Graph1, V-_), Good = true, Good = false),
    (   Good = true, member(V-Es, Graph0) ->
        extract_subgraph_(Es, Graph0, [V-Es|Graph1], Graph2)
    ;   Graph2 = Graph1
    ),
    /* (   \+ member(V-_, Graph1), member(V-Es, Graph0) ->
        extract_subgraph_(Es, Graph0, [V-Es|Graph1], Graph2)
    ;   Graph2 = Graph1
    ),
    % */
    extract_subgraph_(Vs, Graph0, Graph2, Graph).

:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

% Run: ordines -g 'dep:dot_clpz11' -g halt init > /tmp/digraph.gv
% Run: dot /tmp/digraph.gv -Tsvg > /tmp/graph.svg
dot_clpz11 :-
    % once(phrase_from_file(dep:seq(Ss), '/tmp/scryer-prolog/src/lib/builtins.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/scryer-prolog/src/toplevel.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/toplevel.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/json_parser.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/simplex.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/quine.pl')),
    once(phrase_from_file(dep:seq(Ss), '/tmp/clpz.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/clpz11.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/new_clpz11.pl')),
    % once(phrase_from_file(dep:seq(Ss), '/tmp/thun.pl')),
    % once(phrase_from_file(dep:seq(Ss), 'dep.pl')),
    phrase(dep:ast(Cls0), Ss),
    % dep:clauses(Cls0, Cls),
    % tfilter(cond_t(is_target), Cls0, Cls),
    % tfilter(is_target, Cls0, Cls),
    tfilter(is_not_directive, Cls0, Cls),
    length(Cls, N),
    write([n, N]), nl,
    phrase(dep:graph, [s(Cls, [])], [s([], Graph0)]),
    % writeq(Graph0), nl, nl,
    BadVertices = [(',')/2, (',')//2, (';')/2, (';')//2, (=)//2, (==)//2,
        var//1, must_be/2, must_be/3, true//0, ground//1, integer//1,
        nonvar//1, (=..)//2],
    % BadVertices = [(',')/2, true/0, false/0, throw/1, (;)/2, (->)/2, (:)/2,
    %     (=)/2],
    % tfilter(filter_vertex(BadVertices), [arg/0-[], arg/1-[], arg/2-[], arg/3-[]|Graph0], Graph1),
    tfilter(filter_vertex(BadVertices), Graph0, Graph1),
    %extract_subgraph([fd_var/1, generated_clauses/1], Graph1, Graph2),
    phrase(dep:index(0), [s(Graph1, [])], [s([], Graph)]),
    phrase(dep:header(Graph), Output),
    format(Output, []), nl.

/*
 *
% */
% Run: ordines -g 'dep:dot_clpz11' -g halt init > /tmp/digraph.gv
% Run: dot /tmp/digraph.gv -Tsvg > /tmp/graph.svg
