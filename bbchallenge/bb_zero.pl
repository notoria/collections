:- library("dcg").


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

read(E) --> state(s(_,E,_)).

write(E) --> state(s(L,_,R), s(L,E,R)).

left --> state(s(L0,E0,R0), s(L,E,R)), { left(L0, E0, R0, L, E, R) }.
left([], E0, R, [], 0, [E0|R]).
left([E|L], E0, R, L, E, [E0|R]).

right --> state(s(L0,E0,R0), s(L,E,R)), { right(L0, E0, R0, L, E, R) }.
right(L, E0, [], [E0|L], 0, []).
right(L, E0, [E|R], [E0|L], E, R).

zero --> state(s([],0,[])).
