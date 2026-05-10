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
    Partial Evaluator.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Maybe it is: https://en.wikipedia.org/wiki/Run-time_algorithm_specialization

%pe(G0, G, Gs)
%pe(element([a,b],X), '$element/2$0'(X), ['$element/2$0'(a),'$element/2$0'(b)])

pe(Cs0, Gs0, Gs) :-
    phrase(map(unfold_clause, Cs0), Cs),
    phrase(map(unfold_and, Gs0), Gs1),
    phrase(map(evaluate(Cs), Gs1), Gs2),
    phrase(failure(Gs2), Gs).

% pe(Cs, G) -->
%     {   phrase(unfold_all, G), Gs0),
%         phrase(map(evaluate(Cs), Gs0), Gs)
%     },
%     failure(Gs).

evaluate(Cs, G) -->
    { \+ \+ catch(call_nth(phrase(mi(20, Cs, G), _, _), 2), _, true) }, !,
    [G].
evaluate(Cs, G) -->
    { copy(G, G0), phrase(mi(20, Cs, G0), _, _) }, !,
    equations(G, G0).
evaluate(_, _) --> [false].


failure(Gs) --> { list_element(Gs, false) }, !, [false].
failure(Gs) --> map(identity, Gs).

%failure(Gs, [false]) :-
%    list_element(Gs, false), !.
%failure(Gs, Gs).

identity(X) --> [X].

equations(X, Y) --> call(equations_(X, Y)).

equations_(X, Y, Eqs0, Eqs) :-
    phrase(equations_(Eqs0, X, Y), Eqs0, Eqs).

equations_(Eqs0, X, Y) -->
    { '$nonvariable'(X), '$nonvariable'(Y) }, !,
    { '$univ'(X, A, N, Xs0, []), '$univ'(Y, A, N, Ys0, []) },
    map(equations_(Eqs0), Xs0, Ys0).
equations_(Eqs0, X, Y) -->
    { list_element([X=Y,Y=X], Eq), \+ list_map(\==(Eq), Eqs0) }, !.
equations_(Eqs0, X, Y) -->
    [X=Y].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta-interpreter.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(N, Cs0, G) :-
    phrase(map(unfold_clause, Cs0), Cs),
    phrase(mi(N, Cs, G), _, _).

mi(N, Cs, G) --> put(counter(N)), put(clauses(Cs)), step([G]).

step([]) --> [].
step([G|_]) -->
    { '$variable'(G) }, !,
    { throw(error(instantiation_error,step//1)) }.
step([G0|Gs]) -->
    {   '$univ'(G0, call, N0, [T|As0], []),
        N0 @> 0,
        '$univ'(T, A, _, As, As0),
        '$skip_max_list'(N, _, As, []),
        '$univ'(G, A, N, As, [])
        %G =.. [A|As]
    },
    !,
    step([G|Gs]).
step([false|_]) -->
    !,
    { false }.
step([(G0,G)|Gs]) -->
    !,
    step([G0,G|Gs]).
step([(G;_)|Gs]) -->
    { G \= (_->_) },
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
    decrease,
    get(clauses(Cs0)),
    % { list_element(Cs0, c(G0,Gs,Gs0)) }.
    {   findall(c(G0,Gs0,Gs), list_element(Cs0, c(G0,Gs0,Gs)), Cs),
        cp_handler(Cs, c(G0,Gs0,Gs))
    }.

% Choice point handler.
cp_handler([C|Cs], C0) :-
    cp_handler_(Cs, C, C0).

cp_handler_([], C, C).
cp_handler_([_|_], C, C).
cp_handler_([C|Cs], _, C0) :-
    cp_handler_(Cs, C, C0).

decrease -->
    get(counter(0)),
    { throw(limit) }.
decrease -->
    get(counter(N)),
    { succ(N0, N) },
    put(counter(N0)).

unfold_clause(T) -->
    { '$variable'(T) }, !,
    { throw(error(instantiation_error,prepare//1)) }.
unfold_clause((H:-B)) -->
    !,
    { phrase(unfold_and(B), Gs, Gs0) },
    [c(H,Gs0,Gs)].
unfold_clause(H) -->
    [c(H,Gs,Gs)].

unfold_and(G) --> { \+ subsumes_term((_,_), G) }, !, [G].
unfold_and((G0,G1)) --> unfold_and(G0), unfold_and(G1).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta-interpreter's storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

get(counter(Z)) --> state(s(Z,_)).
get(clauses(Z)) --> state(s(_,Z)).

put(counter(A)) --> state(s(_,B), s(A,B)).
put(clauses(B)) --> state(s(A,_), s(A,B)).
