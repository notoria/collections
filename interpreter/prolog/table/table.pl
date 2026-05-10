:- library("format").
:- library("list").
:- library("fold").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Interpreters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(G) :-
    '$unique_variables'(G, Vs), B =.. [b|Vs],
    % B = G,
    foldl(solve, [G-B]-[], [true-B|_]-_).

mi(G, T) :-
    '$unique_variables'(G, Vs), B =.. [b|Vs],
    % B = G,
    foldl(solve, [G-B]-[], [T-B|_]-_),
    list_element([false,true], T).

check(G, Gs0, Gs1, Gs, H, Hs0, Hs) :-
    list_select(H0-Fs0, Hs0, Hs1), variant(H0, H), !,
    '@check'(Fs0, G, Gs0, Gs1, Gs, H0, Hs0, Hs).
check(G, _Gs0, Gs1, Gs, H, Hs0, Hs) :-
    Gs = Gs1,
    Hs = [H-[G]|Hs0].

'@check'(Fs0, _Hs1, G, Gs0, Gs1, Gs, _H0, Hs0, Hs) :-
    list_element(Fs0, G0), variant(G0, G), !,
    Gs = Gs0,
    Hs = Hs0.
'@check'(Fs0, Hs1, G, Gs0, Gs1, Gs, H0, Hs0, Hs) :-
    list_append(Fs0, [G], Fs),
    Gs = Gs1,
    Hs = [H0-Fs|Hs1].

% solve(Gs, _) :-
%     portray_clause(user_error, Gs),
%     false.
solve([G-B|Gs0]-Hs0, Gs-Hs) :-
    copy_term(G, H),
    solve(B, G, Gs0, Gs1),
    check(G, Gs0, Gs1, Gs, H, Hs0, Hs).

solve(B, G0, Gs0, Gs) :-
    \+ constr(G0), !,
    % findall(G-B, db(G0, G), Gs, Gs0).
    findall(G-B, db((G0 :- G)), Gs1),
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
    % findall((G,G1)-B, db(G0, G), Gs, Gs0).
    findall((G,G1)-B, db((G0 :- G)), Gs1),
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
%     findall(G-B, db(G0, G), Gs1),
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

db((A=A :- true)).
db((p(a) :- true)).
db((p(b) :- true)).
db((p(c) :- true)).
db((q(_) :- true)).
db((q(a) :- true)).
db((q(a) :- true)).
db((element([E|_],E) :- true)).
db((element([_|Es],E) :- element(Es,E))).
db((member(E0,[E|Es]) :- member(E0,E,Es))).
db((member(E0,E0,_) :- true)).
db((member(E0,_,[E|Es]) :- member(E0,E,Es))).
