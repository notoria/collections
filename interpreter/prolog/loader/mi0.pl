% Pure Prolog mostly.
:- library("dcg").
:- library("list").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    States.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].
% state(S0, S), [S] --> [S0,S].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Loader.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

load_from_file(Path, Ts) -->
    load(paths([])),
    load(segments(["."])),
    load(terms(Ts0,Ts0)),
    directive(include(Path)),
    load(terms(Ts,[])).

load_from_stream(Stream, Ts) -->
    load(stream(Stream)),
    load(paths([])),
    load(segments(["."])),
    load(terms(Ts0,Ts0)),
    load_from_stream(Stream),
    load(terms(Ts,[])).

load_from_stream(Stream) -->
    store(stream(Stream)),
    { '$read_term'(Stream, T0, _, _, _) },
    store(term(T0)),
    map(read, _),
    load(term(T)),
    { '$term_nonvariable'(T), T = end_of_file }, !.

read(_) -->
    load(term(T)),
    { '$term_variable'(T) }, !,
    { throw(error(domain_error(invalid_clause,T),load//1)) }.
read(_) -->
    load(term(T0)),
    { list_element([(?-D),(:-D)], T0) }, !,
    directive(D),
    load(stream(S)),
    { '$read_term'(S, T, _, _, _) },
    store(term(T)).
read(_) -->
    load(stream(S)),
    { '$read_term'(S, T, _, _, _) },
    push(term(T)).

directive(include(Path0)) -->
    load(segments(Segments0)),
    load(stream(Stream0)),
    { path_handler(Path0, Path, Segments0, Segments) },
    load(paths(Paths)),
    { \+ list_element(Paths, Path) }, !,
    push(path(Path)),
    store(segments(Segments)),
    state(Q0, Q),
    {   Options = [type(text),reposition(false),eof_action(reset)],
        open_stream_from_file(Path, [read], Options, Stream),
        execute_cleanup(
            phrase(load_from_stream(Stream), [Q0|_], [Q]),
            close_stream(Stream, [])
        )
    },
    store(segments(Segments0)),
    store(stream(Stream0)).
directive(include(_)) --> [].
directive(op(P,S,A)) -->
    { '$put_operator'(P, S, A) }.

identity(X) --> [X].

path_handler(Path0, Path, Segments0, Segments) :-
    list_last(Path0, /), !,
    throw(error(domain_error(invalid_path,Path0),path_handler/4)).
path_handler(Path0, Path, Cs0, Cs) :-
    once(phrase(join("/", Cs1), Path0)),
    list_append(Cs2, [File0], Cs1),
    \+ list_element(File0, /), !,
    file_extension(File0, File),
    phrase(map(map(identity), [Cs0,Cs2]), Cs),
    phrase(map(map(identity), [Cs,[File]]), Cs3),
    phrase(join("/", Cs3), Path).

join(Cs0, []) --> [].
join(Cs0, [Cs|Css]) -->
    map(identity, Cs), map('@join'(Cs0), Css).

'@join'(Cs0, Cs) --> map(identity, Cs0), map(identity, Cs).

file_extension(File, File) :-
    list_append(_, ".pl", File), !.
file_extension(File0, File) :-
    list_append(File0, ".pl", File).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Loader's storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

load(stream(Z))   --> state(s(Z,_,_,_,_,_)).
load(paths(Z))    --> state(s(_,Z,_,_,_,_)).
load(segments(Z)) --> state(s(_,_,Z,_,_,_)).
load(term(Z))     --> state(s(_,_,_,Z,_,_)).
load(terms(Y,Z))  --> state(s(_,_,_,_,Y,Z)).

store(stream(A))   --> state(s(_,B,C,D,E,F), s(A,B,C,D,E,F)).
store(paths(B))    --> state(s(A,_,C,D,E,F), s(A,B,C,D,E,F)).
store(segments(C)) --> state(s(A,B,_,D,E,F), s(A,B,C,D,E,F)).
store(term(D))     --> state(s(A,B,C,_,E,F), s(A,B,C,D,E,F)).
store(terms(E,F))  --> state(s(A,B,C,D,_,_), s(A,B,C,D,E,F)).

push(path(Path)) -->
    load(paths(Paths)),
    store(paths([Path|Paths])).
push(term(T)) -->
    load(term(T0)),
    load(terms(Ts0,[T0|Ts])),
    store(terms(Ts0,Ts)),
    store(term(T)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta-interpreter.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(Cs0, G) :-
    phrase(map(unfold_clause, Cs0), Cs),
    phrase(mi(Cs, G), _, _).

mi(Cs, G) --> put(clauses(Cs)), step([G]).

step([]) --> [].
step([G|_]) -->
    { '$term_variable'(G) }, !,
    { throw(error(instantiation_error,step//1)) }.
step([G0|Gs]) -->
    {   '$term_functor'(G0, call, A0),
        A0 @> 0,
        '$term_univ'(G0, [call,F|As0]),
        '$term_univ'(F, [N|As1]),
        list_append(As1, As0, As),
        '$term_univ'(G, [N|As])
    },
    % {   '$univ'(G0, call, N0, [T|As0], []),
    %     N0 @> 0,
    %     '$univ'(T, A, _, As, As0),
    %     '$skip_max_list'(N, _, As, []),
    %     '$univ'(G, A, N, As, [])
    %     %G =.. [A|As]
    % },
    !,
    step([G|Gs]).
step([false|_]) -->
    !,
    { false }.
step([(G0,G)|Gs]) -->
    !,
    step([G0,G|Gs]).
step([(G;_)|Gs]) -->
    % { G \= (_->_) },
    { \+ subsumes((_->_), G) },
    step([G|Gs]).
step([(G0->G;_)|Gs]) -->
    step([G0]),
    !,
    step([G|Gs]).
step([(_;G)|Gs]) -->
    !,
    step([G|Gs]).
step([(G0->G)|Gs]) -->
    step([G0]),
    !,
    step([G|Gs]).
step([G0|Gs0]) -->
    solve(G0, Gs0, Gs),
    step(Gs).

solve(G0, Gs0, Gs) -->
    get(clauses(Cs0)),
    % { list_element(Cs0, c(G0,Gs,Gs0)) }.
    {   findall(c(G0,Gs0,Gs), list_element(Cs0, c(G0,Gs0,Gs)), Cs),
        '$list_element'(Cs, c(G0,Gs0,Gs))
    }.

unfold_clause(T) -->
    { '$term_variable'(T) }, !,
    { throw(error(instantiation_error,prepare//1)) }.
unfold_clause((H:-B)) -->
    !,
    { phrase(unfold_and(B), Gs, Gs0) },
    [c(H,Gs0,Gs)].
unfold_clause(H) -->
    [c(H,Gs,Gs)].

unfold_and(G) --> { \+ subsumes((_,_), G) }, !, [G].
unfold_and((G0,G1)) --> unfold_and(G0), unfold_and(G1).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta-interpreter's storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

get(clauses(Z)) --> state(s(Z)).

put(clauses(A)) --> state(s(_), s(A)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    false,
    mi([A=A], T=true),
    writeq(T), nl,
    false.
test :-
    % false,
    phrase(load_from_file("dcgs.pl", Ts), _, _),
    writeq(Ts), nl,
    false.
test :-
    false,
    phrase(load_from_stream(user_input, Ts), Q0, Q),
    writeq(Q0), nl,
    writeq(Q), nl,
    writeq(Ts), nl,
    false.
