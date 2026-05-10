solve(A) :-
    call((s(A, true, Cut, After),
    (   Cut = true, !,
        solve(After)
    ;   true
    ))).
    % solve_(Cut, After).

solve_(true, G) :-
    solve(G).
solve_(false, _).

s_goal(G) :-
    % head_body((G:-B)),
    findall((G:-B), head_body((G:-B)), HBs), '$list_element'(HBs, (G:-B)),
    solve(B).

s(true, B, Cut, After) :- !,
    s_next(B, Cut, After).
s(!, B, true, B) :- !.
s((A,B), C, Cut, After) :- !,
    s(A, (B,C), Cut, After).
s((A;B), C, Cut, After) :- !,
    s_choice(A, B, C, Cut, After).
s(A, B, Cut, After) :-
    s_goal(A),
    s_next(B, Cut, After).

s_next(true, false, _).
s_next((A,B), Cut, After) :-
    s(A, B, Cut, After).

s_choice(A, _, C, Cut, After) :-
    s(A, C, Cut, After).
s_choice(_, B, C, Cut, After) :-
    s(B, C, Cut, After).

head_body((=(E,E) :- true)).
head_body((p(a) :- true)).
head_body((p(b) :- true)).
head_body((q(_) :- true)).
head_body((q(0) :- true)).
head_body((element([E|_], E) :- true)).
head_body((element([_|Es], E) :- element(Es, E))).
