:- library("list").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Direct.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

tree(G, R) :-
    variable(G), !,
    R = error(error(instantiation_error,tree/2)).
tree(catch(G0,E,G), R) :- !,
    tree(G0, R0),
    tree_catch(R0, E, G, R).
tree(throw(E), error(E)) :- !.
tree(true, R) :- !,
    R = succeed.
tree(false, _) :- !,
    false.
tree((G0,G), R) :- !,
    tree(G0, R0),
    tree_conj(R0, G, R).
tree(G, R) :-
    % head_body(G, B),
    findall(G-B, head_body(G, B), GBs), list_element(GBs, G-B),
    tree(B, R).

tree_catch(succeed, _, _, succeed).
% tree_catch(error(E), E, G, R) :- !,
%     tree(G, R), !.
tree_catch(error(E0), E, G, R) :-
    copy(G-E, G0-E0), !,
    tree((G0,G=G0,E=E0), R), !.
    % tree(G0, R), !,
    % tree_unify(R, G-E, G0-E0).
tree_catch(error(E), _, _, error(E)).

tree_unify(succeed, E, E).
tree_unify(error(_), _, _).

tree_conj(succeed, G, R) :-
    tree(G, R).
tree_conj(error(E), _, error(E)).

head_body(=(E,E), true).
head_body(p(a), true).
head_body(p(b), true).
head_body(q(_), true).
head_body(q(0), true).
head_body(writeq(T), true) :-
    writeq(T).
head_body(nl, true) :-
    nl.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Continuation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

solve(G) :-
    % '@solve'(top([G])).
    '@solve'(G, top([])).

solve(G, E) :-
    % '@solve'(push([G],E,true,top([]))).
    '@solve'(G, push([],E,true,top([]))).

'@solve'(top([])).
'@solve'(top([G|Gs])) :-
    '@solve'(G, top(Gs)).
'@solve'(push([],_,_,Qs)) :-
    '@solve'(Qs).
'@solve'(push([G|Gs],E,R,Qs)) :-
    '@solve'(G, push(Gs,E,R,Qs)).

'@solve'(catch(G,E,R), Qs) :-
    !,
    '@solve'(G, push([],E,R,Qs)).
'@solve'(throw(E), Qs) :-
    !,
    solve_throw(E, Qs).
'@solve'(false, _) :-
    !,
    false.
'@solve'(true, Qs) :-
    !,
    '@solve'(Qs).
'@solve'((G0,G), Qs0) :-
    !,
    push(G, Qs0, Qs),
    '@solve'(G0, Qs).
'@solve'(G, Qs) :-
    % head_body(G, B),
    findall(G-B, head_body(G, B), GBs), list_element(GBs, G-B),
    '@solve'(B, Qs).

solve_throw(E0, push(_,E,G,Qs)) :-
    copy(G-E, G0-E0), !,
    '@solve'((G0,G=G0,E=E0), Qs), !.
solve_throw(E0, push(_,_,_,Qs)) :-
    solve_throw(E0, Qs).

push(G, top(Gs), top([G|Gs])).
push(G, push(Gs,E,R,Qs), push([G|Gs],E,R,Qs)).
