:- library("dcg").
:- library("list").
:- library("is").

'@goal'(',', G, S, (G,S)).

goals_goal([], true).
goals_goal([G0|Gs], G) :-
    list_reversed([G0|Gs], [G1|Rs]),
    list_foldl('@goal'(','), Rs, G1, G).

goal(E0, E) -->
    { variable(E0) }, !,
    [E is E0].
goal(E0, E) -->
    { integer(E0) }, !,
    { E = E0 }.
goal(E0+E1, E) -->
    { E0 == E1 }, !,
    goal(E0, E2),
    ['$integer_mul'(2, E2, E)].
goal(E0+E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_add'(E2, E3, E)].
goal(E0-E1, E) -->
    { E0 == E1 }, !,
    goal(E0, _),
    [E = 0].
goal(E0-E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_add'(E, E3, E2)].
goal(E0*E1, E) -->
    { E0 == E1 }, !,
    goal(E0, E2),
    ['$integer_mul'(E2, E2, E)].
goal(E0*E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_mul'(E2, E3, E)].
goal(E0/E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_mul'(E, E3, E2)].
goal(E0//E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_ddqr'(floor, E2, E3, E, _)].
goal(E0 mod E1, E) -->
    { E0 == E1 }, !,
    goal(E0, E2),
    [E2 \= 0, E = 0].
goal(E0 mod E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_ddqr'(floor, E2, E3, _, E)].
goal(E0^E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_exp'(E2, E3, E)].
goal(gcd(E0,E1), E) -->
    { E0 == E1 }, !,
    goal(E0, E).
goal(gcd(E0,E1), E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_gcd'(E2, E3, E)].
goal(lcm(E0,E1), E) -->
    { E0 == E1 }, !,
    goal(E0, E).
goal(lcm(E0,E1), E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_lcm'(E2, E3, E)].
goal(min(E0,E1), E) -->
    { E0 == E1 }, !,
    goal(E0, E).
goal(min(E0,E1), E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_min'(E2, E3, E)].
goal(max(E0,E1), E) -->
    { E0 == E1 }, !,
    goal(E0, E).
goal(max(E0,E1), E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_max'(E2, E3, E)].
goal(E0<<E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_shl'(E3, E2, E)].
goal(E0>>E1, E) -->
    goal(E0, E2),
    goal(E1, E3),
    ['$integer_shr'(E3, E2, E)].
goal(-E0, E) -->
    goal(E0, E1),
    ['$integer_add'(E, E1, 0)].
goal(abs(E0), E) -->
    goal(E0, E1),
    ['$integer_abs'(E1, E)].
goal(sign(E0), E) -->
    goal(E0, E1),
    ['$integer_sgn'(E1, E)].
goal(msb(E0), E) -->
    goal(E0, E1),
    ['$integer_msb'(E1, E)].
goal(lsb(E0), E) -->
    goal(E0, E1),
    ['$integer_lsb'(E1, E)].
goal(popcount(E0), E) -->
    goal(E0, E1),
    ['$integer_ct1'(E1, E)].

goal(E is E0) --> goal(E0, E).

goal_expansion(E is E0, G) :-
    \+ variable(E0),
    \+ integer(E0),
    phrase(goal(E0, E), Gs),
    goals_goal(Gs, G).
