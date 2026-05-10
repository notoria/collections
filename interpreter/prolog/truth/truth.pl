:- library("dcg").
:- library("list").

mi(G, Gs, T) :-
    phrase(solve(G, T), Gs).

step(_, false, false) --> [].
step(G, true, T) -->
    solve(G, T).

solve(true, T) --> !, { T = true }, [true].
solve(false, T) --> !, { T = false }, [false].
solve((G0,G), T) --> !, step(G0, true, T0), step(G, T0, T).
solve(G0, T) -->
    [G0],
    { term_functor(G0, F), term_functor(G1, F), head_body(G1, G) },
    solve_goal(G0, G1, G, T).

solve_goal(G0, G0, G, T) -->
    !,
    solve(G, T).
solve_goal(_, _, _, false) --> [].

head_body(p(a), true).
head_body(p(b), true).
head_body(element([E|_], E), true).
head_body(element([_|Es], E), element(Es, E)).
