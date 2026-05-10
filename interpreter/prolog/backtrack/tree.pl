:- library("format").
:- library("dcg").
:- library("list").
:- library("fold").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

goal(',', G, S, (G,S)).
goal(';', G, S, (G;S)).

goals_goal(',', Gs0, G) :-
    list_reversed(Gs0, [G1|Gs1]),
    list_foldl(goal(','), Gs1, G1, G).
goals_goal(';', Gs0, G) :-
    list_reversed(Gs0, [G1|Gs1]),
    list_foldl(goal(';'), Gs1, G1, G).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

equations(X, Y, S0, S) :-
    phrase('@equations'(X, Y), Eqs0),
    % '$sort'(@<, Eqs0, Eqs),
    '$uniques'(Eqs0, Eqs),
    list_append(Eqs, S, S0).

'@equations'(X, Y) -->
    { X == Y }, !.
'@equations'(X, Y) -->
    { nonvariable(X), nonvariable(Y) }, !,
    {   term_functor(X, F), term_functor(Y, F),
        X =.. [N|Xs0], Y =.. [N|Ys0]
    },
    map('@equations', Xs0, Ys0).
'@equations'(X0, Y0) -->
    { '$compare'(_, X0, Y0, X, Y) },
    [X=Y].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Interpreters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(G) :-
    foldl(solve, [G-G], [true-G|_]).

mi(G, T) :-
    foldl(solve, [G-G], [T-G|_]),
    list_element([false,true], T).

solve([G-B|Gs0], Gs) :-
    solve(B, G, Gs0, Gs).

solve(B, G0, Gs0, Gs) :-
    \+ constr(G0), !,
    findall(G-B, head_body(G0, G), Gs, Gs0).
solve(B, true, Gs, Gs).
solve(B, false, Gs, Gs).
solve(B, (G0,G1), Gs0, Gs) :-
    solve_conjunction(B, G0, G1, Gs0, Gs).
solve(B, (G0;G1), Gs0, Gs) :-
    G0 \= (_->_), !,
    solve_disjunction(B, G0, G1, Gs0, Gs).
solve(B, (G0->G1;G2), Gs0, Gs) :-
    % throw(unimplemented),
    solve_if_then_else(B, G0, G1, G2, Gs0, Gs).
solve(B, (G0->G1), Gs0, Gs) :-
    % throw(unimplemented),
    solve_if_then(B, G0, G1, Gs0, Gs).
solve(B, once(G0), Gs0, Gs) :-
    throw(unimplemented),
    solve_once(B, G0, Gs0, Gs).

solve_conjunction(B, G0, G1, Gs0, Gs) :-
    \+ constr(G0), !,
    findall((G,G1)-B, head_body(G0, G), Gs, Gs0).
solve_conjunction(B, false, G1, Gs, [false-B|Gs]).
solve_conjunction(B, true, G1, Gs, [G1-B|Gs]).
solve_conjunction(B, (F0,F1), G1, Gs0, Gs) :-
    solve_conjunction(B, F0, (F1,G1), Gs0, Gs).
% solve_conjunction(B, (F0;F1), G1, Gs, [(F0,G1)-B,(F1,G1)-B|Gs]).
solve_conjunction(B, (F0;F1), G1, Gs0, Gs) :-
    F0 \= (_->_), !,
    Gs = [(F0,G1)-B,(F1,G1)-B|Gs0].
solve_conjunction(B, (F0->F1;F2), G1, Gs0, Gs) :-
    Gs1 = [(F0->F1;F2)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G,G1)-B|Gs0].
solve_conjunction(B, (F0->F1), G1, Gs0, Gs) :-
    Gs1 = [(F0->F1)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G,G1)-B|Gs0].

solve_disjunction(B, G0, G1, Gs, [G0-B,G1-B|Gs]).

solve_if_then_else(B, false, G1, G2, Gs, [false-B,(G2,true)-B|Gs]).
solve_if_then_else(B, true, G1, G2, Gs, [(G1,true)-B|Gs]).
solve_if_then_else(B, (F0,F1), G1, G2, Gs0, Gs) :-
    Gs1 = [(F0,F1)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1;G2)-B|Gs0].
solve_if_then_else(B, (F0;F1), G1, G2, Gs0, Gs) :-
    list_map(dif(F0), [true,false]),
    F0 \= (_->_), !,
    Gs1 = [F0-B,F1-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1;G2)-B|Gs0].
solve_if_then_else(B, (F0->F1;F2), G1, G2, Gs0, Gs) :-
    Gs1 = [(F0->F1;F2)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1;G2)-B|Gs0].
solve_if_then_else(B, (false;G0), G1, G2, Gs, [(G0->G1;G2)-B|Gs]).
solve_if_then_else(B, (true;_), G1, G2, Gs, [G1-B|Gs]).
solve_if_then_else(B, (F0->F1), G1, G2, Gs0, Gs) :-
    Gs1 = [(F0->F1)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1;G2)-B|Gs0].

solve_if_then(B, G0, G1, Gs0, Gs) :-
    \+ constr(G0), !,
    findall(G-B, head_body(G0, G), Gs2, Gs0),
    list_map(unsolve(B), Gs2, Gs3),
    goals_goal(';', Gs3, G),
    Gs = [(G->G1)-B|Gs0].
solve_if_then(B, false, G1, Gs, [false-B|Gs]).
solve_if_then(B, true, G1, Gs, [(G1,true)-B|Gs]).
solve_if_then(B, (F0,F1), G1, Gs0, Gs) :-
    Gs1 = [(F0,F1)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1)-B|Gs0].
solve_if_then(B, (F0;F1), G1, Gs0, Gs) :-
    list_map(dif(F0), [true,false]),
    F0 \= (_->_), !,
    Gs1 = [F0-B,F1-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1)-B|Gs0].
solve_if_then(B, (F0->F1;F2), G1, Gs0, Gs) :-
    Gs1 = [(F0->F1;F2)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1)-B|Gs0].
solve_if_then(B, (false;G0), G1, Gs, [(G0->G1)-B|Gs]).
solve_if_then(B, (true;_), G1, Gs, [(G1,true)-B|Gs]).
solve_if_then(B, (F0->F1), G1, Gs0, Gs) :-
    Gs1 = [(F0->F1)-B],
    list_foldl(
        call, [solve,list_map(unsolve(B)),goals_goal(';')], Gs1, G
    ),
    % throw(unimplemented),
    Gs = [(G->G1)-B|Gs0].

unsolve(B, G0-B0, G) :-
    phrase(equations(B, B0), Gs),
    goals_goal(',', [G0|Gs], G).

step(B, G0, G) :-
    \+ constr(G0), !,
    solve([G0-B], Gs0),
    list_map(unsolve(B), Gs0, Gs1),
    goals_goal(';', Gs1, G).
step(B, true, true).
step(B, false, false).
step(B, (G0,G1), G) :-
    solve([(G0,G1)-B], Gs0),
    list_map(unsolve(B), Gs0, Gs1),
    goals_goal(';', Gs1, G).
step(B, (true;_), true).
% step(B, (false;_), false). % not possible? not right?? too complicated.
step(B, (G0;G1), G) :-
    G0 \= (_->_), !,
    solve([G0-B,G1-B], Gs0),
    list_map(unsolve(B), Gs0, Gs1),
    goals_goal(';', Gs1, G).
step(B, (G0->G1;G2), G) :-
    solve([(G0->G1;G2)-B], Gs0),
    list_map(unsolve(B), Gs0, Gs1),
    goals_goal(';', Gs1, G).
step(B, (G0->G1), G) :-
    solve([(G0->G1)-B], Gs0),
    list_map(unsolve(B), Gs0, Gs1),
    goals_goal(';', Gs1, G).

constr(true).
constr(false).
constr(!).
constr((_,_)).
constr((_;_)).
constr((_->_)).
constr(_=_).

'@unsolve'(B, G0, G) :-
    phrase(equations(B, B0), Gs),
    goals_goal(',', [G0|Gs], G).

prove(G0, G) :-
    foldl(prove(G0), G0, G).

failure(B, [], [false-B]).
failure(B, [G|Gs], [G|Gs]).

% Unification is likely wrong.

prove(B, G0, G) :-
    \+ constr(G0), !,
    portray_clause(user_error, G0),
    findall(G-B, head_body(G0, G), Gs0),
    portray_clause(user_error, Gs1),
    list_map(unsolve(B), Gs0, Gs1), % variant? number of bodies
    failure(Gs1, Gs2),
    portray_clause(user_error, Gs2),
    goals_goal(';', Gs2, G).
% prove(B, false, false).
% prove(B, true, true).
prove(B, E0=E1, G) :-
    prove_unify(E0, E1, G).
prove(B, (G0,G1), G) :-
    prove_conjunction(B, G0, G1, G).
prove(B, (G0;G1), G) :-
    prove_disjunction(B, G0, G1, G).

prove_unify(E, E, true) :- !.
prove_unify(E0, E1, false) :- E0 \= E1, !.

prove_conjunction(B, G0, G1, G) :-
    \+ constr(G0), !,
    findall((G,G1)-B, head_body(G0, G), Gs0),
    list_map(unsolve(B), Gs0, Gs1),
    failure(Gs1, Gs2),
    goals_goal(';', Gs2, G).
prove_conjunction(B, E0=E1, G1, G) :-
    prove_unify(E0, E1, G2),
    prove_conjunction(B, G2, G1, G).
prove_conjunction(B, false, _, false).
prove_conjunction(B, true, G, G).
prove_conjunction(B, (F0,F1), G, (F0,F1,G)).
% prove_conjunction(B, (F0;F1), G, (F0,G;F1,G)).
prove_conjunction(B, (F0;F1), G1, G) :-
    prove_disjunction(B, F0, F1, F),
    G = (F,G1).

prove_disjunction(B, G, _, G).
prove_disjunction(B, _, G, G).
% prove_disjunction(B, G0, G1, G) :-
%     \+ constr(G0), !,
%     findall(G, head_body(G0, G), Gs0, [G1]),
%     list_map('@unsolve'(B), Gs0, Gs1),
%     goals_goal(';', Gs1, G).
% prove_disjunction(B, E0=E1, G1, G) :-
%     prove_unify(E0, E1, G2),
%     prove_disjunction(B, G2, G1, G).
% % prove_disjunction(B, false, _, false). % Alternative.
% prove_disjunction(B, false, G, G).
% prove_disjunction(B, true, _, true).
% % prove_disjunction(B, true, G, G). % Alternative.
% prove_disjunction(B, (F0,F1), G1, G) :-
%     prove_conjunction(B, F0, F1, F),
%     G = (F;G1).
% prove_disjunction(B, (F0;F1), G, (F0;F1;G)).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Database.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

head_body(A=A, true).
head_body(p(a), true).
head_body(p(b), true).
head_body(p(c), true).
head_body(element([E|_],E), true).
head_body(element([_|Es],E), element(Es,E)).
