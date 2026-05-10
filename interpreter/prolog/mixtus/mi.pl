solve(A) :-
    s(A, true).

s_goal(G) :-
    % head_body((G:-B)),
    findall((G:-B), head_body((G:-B)), HBs), '$list_element'(HBs, (G:-B)),
    solve(B).

s(true, C) :- !,
    s_next(C).
s((A,B), C) :- !,
    s(A, (B,C)).
s((A;B), C) :- !,
    s_choice(A, B, C).
s(A, C) :-
    s_goal(A),
    s_next(C).

s_next(true).
s_next((A,B)) :-
    s(A, B).

s_choice(A, _, C) :-
    s(A, C).
s_choice(_, B, C) :-
    s(B, C).

head_body((=(E,E) :- true)).
head_body((p(a) :- true)).
head_body((p(b) :- true)).
head_body((q(_) :- true)).
head_body((q(0) :- true)).
head_body((element([E|_], E) :- true)).
head_body((element([_|Es], E) :- element(Es, E))).
