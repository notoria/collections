:- use_module(library(error)).
:- use_module(library(lists), [member/2]).

xgcd(A, B, R, U, V) :-
    (   member(N, [A, B]), var(N) -> instantiation_error(xgcd/5)
    ;   member(N, [A, B]), \+ integer(N) -> type_error(integer, N, xgcd/5)
    ;   xgcd_(B, A, R, 1, 0, 0, 1, U, V)
    ).

xgcd_(0, R, R, U, V, _, _, U, V) :- !.
xgcd_(B0, A0, R, U0, V0, U1, V1, U, V) :-
    B0 =\= 0,
    R0 is A0 mod B0,
    Q0 is A0 div B0,
    U2 is U0 - Q0 * U1,
    V2 is V0 - Q0 * V1,
    xgcd_(R0, B0, R, U1, V1, U2, V2, U, V).
