:- library("format").
:- library("list").
:- library("fold").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Interpreters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(G) :-
    foldl(solve, G, true).

mi(G, T) :-
    foldl(solve, G, T),
    list_element([false,true], T).

solve(G0, G) :-
    \+ constr(G0), !,
    findall(H-G0, head_body(G0, H), Gs1),
    failure(Gs1, Gs),
    list_element(Gs, G-G0).
solve(true, _) :-
    false.
solve(false, _) :-
    false.
solve((G0,G1), G) :-
    solve_conjunction(G0, G1, G).
solve((G0;G1), G) :-
    solve_disjunction(G0, G1, G).
% solve(once(G0), G) :-
%     solve_once(G0, G).

solve_conjunction(G0, G1, G) :-
    \+ constr(G0), !,
    findall(H-G0, head_body(G0, H), Gs1),
    failure(Gs1, Gs),
    list_element(Gs, G2-G0),
    G = (G2,G1).
solve_conjunction(false, _, false).
solve_conjunction(true, G, G).
solve_conjunction((F0,F1), G, (F,G)) :-
    solve_conjunction(F0, F1, F).
solve_conjunction((G0;_), G, (G0,G)).
solve_conjunction((_;G0), G, (G0,G)).

% solve_disjunction(G0, G1, G) :-
%     \+ constr(G0), !,
%     findall(H, head_body(G0, H), Gs1),
%     failure(Gs1, Gs),
%     list_element(Gs, G2),
%     G = (G2;G1).
solve_disjunction(G, _, G).
solve_disjunction(_, G, G).


% solve_once(G0, G) :-
%     % TODO case: G0 = (true ; false)
%     \+ list_element([true,false], G0), !,
%     phrase(unfold_disjunction(G0), [G1|Gs1]),
%     if_(G1=true, Gs2 = [G1], '@solve_once'([G1|Gs1], Gs2)),
%     fold_disjunction(Gs2, G1),
%     G = once(G1).
% solve_once(G0, Gs0, Gs) :-
%     \+ constr(G0), !,
%     findall(H-G0, head_body(G0, H), Gs1),
%     failure(Gs1, Gs2),
%     fold_disjunction(Gs2, G1),
%     G = once(G1).
% solve_once((G0,G1), G) :-
%     findall(G2, solve_conjunction(G0, G1, G2), Gs0),
%     fold_disjunction(Gs0, G3),
%     G = once(G3).
% solve_once((G0;G1), Gs0, Gs) :-
%     if_(G0=true, Gs1=[G0], findall(H, solve(G0, H), Gs1)),
%     fold_disjunction(Gs1, G),
%     G = once((G2;G3)).
% solve_once(true, true).
% solve_once(false, false).


constr(true).
constr(false).
constr(!).
constr((_,_)).
constr((_;_)).
constr((_->_)).

failure([], [false-_]).
failure([G|Gs], [G|Gs]).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Database.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

head_body(A=A, true).
head_body(p(a), true).
head_body(p(b), true).
head_body(p(c), true).
head_body(element([E|_],E), true).
head_body(element([_|Es],E), element(Es,E)).
head_body(member(E0,[E|Es]), member(E0,E,Es)).
head_body(member(E0,E0,_), true).
head_body(member(E0,_,[E|Es]), member(E0,E,Es)).
