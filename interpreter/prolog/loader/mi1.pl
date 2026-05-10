% Pure Prolog mostly.
:- library("dcg").
:- library("list").
:- include("loader").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    States.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].
% state(S0, S), [S] --> [S0,S].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(X) --> [X].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta-interpreter.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(Cs0, G_0) :-
    phrase(map(unfold_clause, Cs0), Cs),
    phrase(mi(Cs, G_0), _, _).

mi(Cs, G) --> put(clauses(Cs)), step([G]).

step([]) --> [].
step([G|Gs]) -->
    solve(G, Gs).
% step([G|_]) -->
%     { variable(G) }, !,
%     { throw(error(instantiation_error,step//1)) }.
% step([G0|Gs]) -->
%     {   '$term_functor'(G0, call, A0),
%         A0 @> 0,
%         '$term_univ'(G0, [call,F|As0]),
%         '$term_univ'(F, [N|As1]),
%         list_append(As1, As0, As),
%         '$term_univ'(G, [N|As])
%     },
%     !,
%     step([G|Gs]).
% step([false|_]) -->
%     !,
%     { false }.
% step([(G0,G)|Gs]) -->
%     !,
%     step([G0,G|Gs]).
% step([(G;_)|Gs]) -->
%     { \+ subsumes((_->_), G) },
%     step([G|Gs]).
% step([(G0->G;_)|Gs]) -->
%     step([G0]),
%     !,
%     step([G|Gs]).
% % step([(G;_)|Gs]) -->
% %     { \+ subsumes((_->_), G) },
% %     step([G|Gs]).
% step([(_;G)|Gs]) -->
%     !,
%     step([G|Gs]).
% step([(G0->G)|Gs]) -->
%     step([G0]),
%     !,
%     step([G|Gs]).
% step([G0|Gs0]) -->
%     solve(G0, Gs0, Gs),
%     step(Gs).

solve(G, _) -->
    { variable(G) }, !,
    { throw(error(instantiation_error,solve//2)) }.
solve(G0, Gs) -->
    {   '$term_functor'(G0, call, A0),
        A0 @> 0,
        '$term_univ'(G0, [call,F|As0]),
        '$term_univ'(F, [N|As1]),
        list_append(As1, As0, As),
        '$term_univ'(G, [N|As])
    },
    !,
    solve(G, Gs).
solve(false, _) -->
    !,
    { false }.
solve(true, Gs) -->
    !,
    step(Gs).
solve((G0,G), Gs) -->
    !,
    solve(G0, [G|Gs]).
% solve((G;_), Gs) -->
%     { \+ subsumes((_->_), G) },
%     step(G, Gs).
solve((G0->G;_), Gs) -->
    solve(G0, []),
    !,
    solve(G, Gs).
solve((G;_), Gs) -->
    { \+ subsumes((_->_), G) },
    solve(G, Gs).
solve((_;G), Gs) -->
    !,
    solve(G, Gs).
solve((G0->G), Gs) -->
    solve(G0, []),
    !,
    solve(G, Gs).
solve(G0, Gs0) -->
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
    % false,
    mi([A=A], T=true),
    writeq(T), nl,
    false.
test :-
    false,
    mi([(always:-always)], always), % loops nicely.
    false.
test :-
    false,
    phrase(load_from_file("dcgs.pl"), Ts),
    writeq(Ts), nl,
    false.
test :-
    false,
    phrase(load_from_stream(user_input), Ts),
    writeq(Ts), nl,
    false.
