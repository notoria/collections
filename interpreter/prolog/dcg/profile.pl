:- library("dcg").

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

mi(G, S) :-
    phrase(mi(G, [], S), _, _).

mi(G, S0, S) -->
    put(statistics(S0)), put(goals([s([G],G)])), get(statistics(S)).

step([]) --> [].
step([G0|Gs0]) -->
    statistics(G0),
    { phrase(solve(G0), Gs, Gs0) },
    step(Gs).

step -->
    get(goals([s([],Bs)|_])),
    get(bindings(Bs)).
step -->
    get(goals([s(Gs0,Bs0)|Gss0])),
    { step(Gs0, Bs0, Gss0, Gss) },
    put(goals(Gss)).

step([], _, Gss, Gss).
step([G0|Gs0], Bs0, Gss0, Gss) :-
    findall(s(Gs,Bs0), phrase(solve(G0), Gs, Gs0), Gss, Gss0).

statistics(G0) -->
    get(statistics(S0)), step([G]), get(statistics(S)).

% decrease --> state(s(0)), { throw(limit) }.
decrease --> state(s(N), s(N0)), { succ(N0, N) }.

solve(true) --> [].
solve((G0,G1)) --> [G0,G1].
solve(loop) --> [loop].
