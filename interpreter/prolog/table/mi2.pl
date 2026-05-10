:- library("fold").
:- library("list").
:- library("format").


q(X) :- p(X).
q(a) :- true.
p(a) :- q(X).

unfold_conjunction(G) --> { \+ subsumes((_,_), G) }, !, [G].
unfold_conjunction((G0,G1)) --> unfold_conjunction(G0), unfold_conjunction(G1).

rule((H:-G), rule(H,Gs)) :-
    phrase(unfold_conjunction(G), Gs).

transform(Cs0, new_goal(A), S0, S) :-
    findall((A:-G), list_element(Cs0, (A:-G)), Cs),
    list_map(rule, Cs, Rho),
    list_append(S0, [A-Rho], S).
transform(Cs0, positive_return, S0, S) :-
    list_select(A0-Rho, S0, S1),
    list_element(Rho, G),
    G = rule(H,Gs),
    list_element(Gs, A),
    false.

solve([]).
solve([_|S]) :-
    solve(S).

% r, o, t. rr(_,_), ro(_,_), ot(_,_), o(_)

test :-
    Cs = [
        (q(X):-p(X))-0,
        (q(a):-true)-1,
        (p(a):-q(X))-2
    ],
    false.
