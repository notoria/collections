% This doesn't work. Test with `(\+)/1`.

mi(G) :-
    solve(G).

solve(G0) :-
    call(
        (   s(G0, true, Cut, G),
            (   Cut = true, !,
                solve(G)
            ;   true
            )
        )
    ).
    % solve_(Cut, G).

solve_(true, G) :-
    solve(G).
solve_(false, _).

goal(G0) :-
    % head_body(G0, G),
    findall(G0-G, head_body(G0, G), GGs), '$list_element'(GGs, G0-G),
    solve(G).

s(false, _, _, _) :- !,
    false.
s(true, C, Cut, After) :- !,
    step(C, Cut, After).
s(!, C, true, C) :- !.
s((G0,G), C, Cut, After) :- !,
    s(G0, (G,C), Cut, After).
s((G0;G), C, Cut, After) :- !,
    choice(G0, G, C, Cut, After).
s(G, C, Cut, After) :-
    goal(G),
    step(C, Cut, After).

step(true, false, _).
step((G,C), Cut, After) :-
    s(G, C, Cut, After).

choice(G, _, C, Cut, After) :-
    s(G, C, Cut, After).
choice(_, G, C, Cut, After) :-
    s(G, C, Cut, After).

head_body(\+G, (G,!,false)).
head_body(\+_, true).
head_body(=(E,E), true).
head_body(p(a), true).
head_body(p(b), true).
head_body(q(_), true).
head_body(q(0), true).
head_body(element([E|_], E), true).
head_body(element([_|Es], E), element(Es, E)).
