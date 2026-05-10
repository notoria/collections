:- library("is").
:- library("dcg").
:- library("fold").
:- library("list").

primes(Ps) :-
    '@primes'(Ps, 1, []).

'@primes'([], _, _).
'@primes'([P|Ps], P0, Qs0) :-
    succ(P0, P1),
    foldl(succ, P1, P),
    list_map(nd(P), Qs0), !,
    list_append(Qs0, [P], Qs),
    '@primes'(Ps, P, Qs).

nd(N, D) :-
    % N mod D > 0.
    '$integer_ddqr'(floor, N, D, _, R),
    R @> 0.

divisor(N) --> { term_compare(R, 1, N) }, '@divisor'(R, 1, N).

'@divisor'(=, N, N) --> [N].
'@divisor'(<, D, N) -->
    { N mod D =:= 0 }, !,
    [D],
    { succ(D, E), term_compare(R, E, N) },
    '@divisor'(R, E, N).
'@divisor'(<, D, N) -->
    { succ(D, E), term_compare(R, E, N) },
    '@divisor'(R, E, N).
