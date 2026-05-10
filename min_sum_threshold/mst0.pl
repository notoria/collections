:- use_module(library(clpz)).
:- use_module(library(lists)).

sum(Ls, S) :-
    sum_(Ls, 0, S).

sum_([], S, S).
sum_([L|Ls], S0, S) :-
    S1 #= L + S0,
    sum_(Ls, S1, S).

solve([], _, _, []).
solve(Ls, T, M, Ms) :-
    T #> 0,
    solve_(Ls, T, M, [], Ms1),
    reverse(Ms1, Ms).

solve_([], _, _, Ms, Ms).
solve_(Ls, T, M, Ms0, Ms) :-
    append(As, Bs, Ls),
    As = [_|_],
    sum(As, S),
    S #>= T,
    S #=< M,
    solve_(Bs, T, M, [As|Ms0], Ms).

solution(Ls, T, Ms, M) :-
    solution_(Ls, T, Ms, sup, M).

solution_(Ls, T, Ms, M0, M) :-
    M1 in 0..M0,
    solve(Ls, T, M1, _),
    !,
    clpz:fd_get(M1, from_to(n(M2), _), _),
    M3 #= M2 - 1,
    (   solution_(Ls, T, Ms, M3, M), !
    ;   end_(Ls, T, Ms, M2, M)
    ).
end_(Ls, T, Ms, M, M) :- solve(Ls, T, M, Ms).
