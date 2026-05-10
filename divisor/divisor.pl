:- library("list").

divisors(N0, Ds) :-
    '$integer_abs'(N0, N),
    findall(
        D, (integer_between(1, N, D), '$integer_ddqr'(floor, N, D, _, 0)), Ds
    ).
