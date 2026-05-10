% :- use_module(library(clpz)).
% :- use_module(library(reif)).

sieve(0, [], 0).
% sieve(1, [2], 1).
sieve(N, Ps, Len) :-
    N #> 0,
    N1 #= N + 1,
    length(Ps0, N),
    Ps0 ins 2..N1,
    % chain(Ps0, #<), % clpfd
    chain(#<, Ps0), % clpz
    sieve_(Ps0, Ps),
    length(Ps, Len).

sieve_([], []).
sieve_([P0|Ps0], [P0|Qs]) :-
    mod_filter(P0, Ps0, Ps1),
    sieve_(Ps1, Qs).

mod_filter(_, [], []).
mod_filter(P, [P0|Ps], Q) :-
    R #= mod(P0, P),
    if_(R = 0,
        mod_filter(P, Ps, Q),
    (
        Q = [Q0|Qs],
        Q0 #= P0,
        mod_filter(P, Ps, Qs)
    )).

test :-
    sieve(0, [], 0),
    sieve(1, [2], 1),
    sieve(100, _, N), N = 26.
