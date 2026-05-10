:- library("list").
:- library("fold").
% :- library("format").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Interpreters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(G) :-
    foldl(solve, [G-G], [true-G|_]).

mi(G, T) :-
    foldl(solve, [G-G], [T-G|_]),
    list_element([false,true], T).

% solve(Gs, _) :-
%     portray_clause(user_error, Gs),
%     false.
solve([G-B|Gs0], Gs) :-
    solve(B, G, Gs0, Gs).

solve(B, G0, Gs0, Gs) :-
    \+ constr(G0), !,
    % findall(G-B, head_body(G0, G), Gs, Gs0).
    findall(G-B, head_body(G0, G), Gs1),
    failure(B, Gs1, Gs2),
    list_append(Gs2, Gs0, Gs).
solve(_, true, Gs, Gs).
solve(_, false, Gs, Gs).
solve(B, (G0,G1), Gs0, Gs) :-
    solve_conjunction(B, G0, G1, Gs0, Gs).
solve(B, (G0;G1), Gs0, Gs) :-
    solve_disjunction(B, G0, G1, Gs0, Gs).


solve_conjunction(B, G0, G1, Gs0, Gs) :-
    \+ constr(G0), !,
    % findall((G,G1)-B, head_body(G0, G), Gs, Gs0).
    findall((G,G1)-B, head_body(G0, G), Gs1),
    failure(B, Gs1, Gs2),
    list_append(Gs2, Gs0, Gs).
solve_conjunction(B, false, _, Gs, [false-B|Gs]).
solve_conjunction(B, true, G1, Gs, [G1-B|Gs]).
solve_conjunction(B, (F0,F1), G1, Gs0, Gs) :-
    solve_conjunction(B, F0, (F1,G1), Gs0, Gs).
solve_conjunction(B, (F0;F1), G1, Gs, [(F0,G1)-B,(F1,G1)-B|Gs]).
% solve_conjunction(B, (F0;F1), G1, Gs0, Gs) :-
%     solve_conjunction(B, F0, G1, [(F1,G1)-B|Gs0], Gs).


solve_disjunction(B, G0, G1, Gs, [G0-B,G1-B|Gs]).


% solve_once(B, G0, Gs0, Gs) :-
%     % TODO case: G0 = (true ; false)
%     \+ list_element([true,false], G0), !,
%     phrase(unfold_disjunction(G0), [G1|Gs1]),
%     if_(G1=true, Gs2 = [G1], '@solve_once'(B, [G1|Gs1], Gs2)),
%     fold_disjunction(Gs2, G),
%     Gs = [once(G)-B|Gs0].
% solve_once(B, G0, Gs0, Gs) :-
%     \+ constr(G0), !,
%     findall(G-B, head_body(G0, G), Gs1),
%     failure(B, Gs1, Gs2),
%     throw(unimplemented),
%     fold_disjunction(Gs3, G),
%     Gs = [once(G)-B|Gs0].
% solve_once(B, (G0,G1), Gs0, Gs) :-
%     solve(B, (G0,G1), [], Gs1),
%     fold_disjunction(Gs1, G),
%     Gs = [once(G)-B|Gs0].
% solve_once(B, (G0;G1), Gs0, Gs) :-
%     if_(G0=true, Gs1=[G0], solve_once(B, G0, [], Gs1)),
%     fold_disjunction(Gs1, G),
%     Gs = [once(G)-B|Gs0].
% solve_once(B, true, Gs, Gs).
% solve_once(B, false, Gs, Gs).


constr(true).
constr(false).
constr(!).
constr((_,_)).
constr((_;_)).
constr((_->_)).

failure(B, [], [false-B]).
failure(_, [G|Gs], [G|Gs]).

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
