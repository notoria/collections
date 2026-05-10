:- use_module(library(clpz)).
:- use_module(library(lists)).

digit10(N, D) :- var(N), var(D), !.
digit10(N, D) :-
    nth0(N, "0123456789", D).

digit58(N, D) :- var(N), var(D), !.
digit58(N, D) :-
    nth0(N, "fZodR9XQDSUm21yCkr6zBqiveYah8bt4xsWpHnJE7jL5VG3guMTKNPAwcF", D).

% base(+N, +B, -Ds).
% base(-N, +B, +Ds).
base(0, _, [0]).
base(1, _, [1]).
base(N, B, Ds) :-
    N #> 1,
    nonvar(B),
    % Ds = [_|_],
    E #>= 0,
    L #= E + 1,
    (   nonvar(Ds), length(Ds, L)
    ;   nonvar(N)
    ),
    N #< B ^ (E + 1),
    N #>= B ^ E,
    labeling([down], [E]),
    length(Ds, L),
    reverse(Ds, RevDs),
    % length(RevDs, L),
    base_(N, B, RevDs).
    % base_(0, N, B, [D|Ds]).

base_(0, _, []).
base_(N0, B, [D|Es]) :-
    N0 #> 0,
    D #>= 0,
    D #=< B,
    N1 #>= 0,
    % N0 #= N1 * B + D, % Bad
    D #= N0 mod B,
    N1 #= N0 // B,
    base_(N1, B, Es).

avbv([a, v|AV], ['B', 'V'|BV]) :-
    % number_chars(M1, AV),
    BV = ['1', E4, E2, '4', E1, '1', E3, '7', E5, E6],
    M1 #>= 0,
    M2 #>= 0,
    M2 #= M1 xor 177451812 + 8728348608,
    M1 #= (M2 - 8728348608) xor 177451812,
    maplist(digit10, Ns, AV),
    maplist(digit58, Ds, [E1, E2, E3, E4, E5, E6]),
    base(M1, 10, Ns),
    base(M2, 58, Ds),
    labeling([], [M1, M2]),
    maplist(digit10, Ns, AV),
    maplist(digit58, Ds, [E1, E2, E3, E4, E5, E6]),
    true.
