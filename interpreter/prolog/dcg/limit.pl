:- library("dcg").

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

mi(G, N) :-
    call_nth(repeat, N),
    phrase(step([G]), [s(N)], _).

step([]) --> [].
step([G0|Gs0]) -->
    decrease,
    { phrase(head_body(G0), Gs, Gs0) },
    step(Gs).

% decrease --> state(s(0)), { throw(limit) }.
decrease --> state(s(N), s(N0)), { succ(N0, N) }.

head_body(true) --> [].
head_body((G0,G1)) --> [G0,G1].
head_body(loop) --> [loop].
