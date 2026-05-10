:- library("format").

mi(G) :-
    solve([G-G], G).

solve(Gs, B) :-
    portray_clause(user_error, Gs),
    false.
solve([true-B|_], B) :-
    true.
solve([false-B|_], B) :-
    false.
solve([!-B0|Gs0], B) :-
    % too hard.
    throw(unimplemented).
solve([(G0,G1)-B0|Gs0], B) :-
    solve([G0-B0], B0),
    solve([G1-B0|Gs0], B).
solve([(G0->G1;_)-B0|Gs0], B) :-
    once(solve([G0-B0], B0), cut, false),
    solve([G1-B0|Gs0], B).
solve([(G0;G1)-B0|Gs0], B) :-
    G0 \= (_->_),
    solve([G0-B0,G1-B0|Gs0], B).
solve([G0-B0|Gs0], B) :-
    step(G0, B0, Gs0, Gs),
    solve(Gs, B).

constr(true).
constr(false).
constr(!).
constr((_,_)).
constr((_;_)).
constr((_->_)).

step(G0, B0, Gs0, Gs) :-
    \+ constr(G0), !,
    findall(G-B0, head_body(G0, G), Gs, Gs0).
step(G0, B0, Gs, Gs) :-
    constr(G0).

% step(true, B0, Gs, Gs) :-
%     true.
% step(false, B0, Gs, Gs) :-
%     false.
% step((G0,G1), B0, Gs0, Gs) :-
%     % findall(G1-B0, solve([G0-B0], B0), Gs, Gs0). % wrong.
%     solve([G0-B0], B0),
%     Gs = [G1-B0|Gs0].
% step((G0;G1), B0, Gs, [G0-B0,G1-B0|Gs]).


head_body(A=A, true).
head_body(p(a), true).
head_body(p(b), true).
head_body(p(c), true).
head_body(element([E|_],E), true).
head_body(element([_|Es],E), element(Es,E)).
