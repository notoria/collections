:- library("is").
:- library("list").
:- library("format").
:- library("dcg").
:- library("fold").

solve :-
    N = 10001,
    % list_length(Ps, N),
    % primes(Ps),
    % list_last(Ps, S),
    call_nth(prime(S), N),
    portray_clause(user_output, S).

nat(N) :-
    variable(N), !,
    foldl(succ, 0, N).
nat(N) :-
    integer(N),
    N @>= 0.

prime(P) :-
    nat(P),
    '@prime'(P).

'@prime'(P) :-
    P @> 2,
    '$integer_nrt'(ceil, 2, P, L),
    between(2, L, D),
    P mod D =:= 0,
    !,
    false.
'@prime'(P) :-
    P @>= 2.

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

