:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(format)).
:- use_module(library(lists)).

state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

/*
S –> S + S
S –> S * S
S –> id
 */

rule0([s], [s, +, s]).
rule0([s], [s, *, s]).
rule0([s], [id]).

run0 --> reduce0, run0.
run0 --> shift0, run0.
run0 --> accept0.

shift0 --> state(S0, S),
    { format("shift: ~q\n", [S0]) },
    {   s(Stack0, [T|Ts]) = S0,
        append(Stack0, [T], Stack),
        S = s(Stack, Ts)
    }.

reduce0 --> state(S0, S),
    { format("reduce: ~q\n", [S0]) },
    {   s(Stack0, Ts) = S0,
        append(Ts0, Ts1, Stack0),
        rule0(Ts2, Ts1),
        append(Ts0, Ts2, Stack),
        S = s(Stack, Ts)
    }.

accept0 --> state(s(_, [])).

/*
S –> S + S
S –> S * S
S –> id
 */

/*
rule00([s(A)], [s(B), +, s(C)]) :-
    A = s(B)+s(C).
rule00([s(A)], [s(B), *, s(C)]) :-
    A = s(B)*s(C).
rule00([s(A)], [A]) :-
    ( var(A) ; atom(A) ; integer(A) ),
    maplist(\=(A), [+, *]).
% */
rule00([s(A)], [s(B), +, s(C)]) :-
    A = B+C.
rule00([s(A)], [s(B), *, s(C)]) :-
    A = B*C.
rule00([s(A)], [A]) :-
    ( var(A) ; atom(A) ; integer(A) ),
    maplist(\=(A), [+, *]).

run00 --> reduce00, run00, !.
run00 --> shift00, run00, !.
run00 --> accept00.

shift00 --> state(S0, S),
    { format("shift: ~q\n", [S0]) },
    {   s(Stack0, [T|Ts]) = S0,
        append(Stack0, [T], Stack),
        S = s(Stack, Ts)
    }.

reduce00 --> state(S0, S),
    { format("reduce: ~q\n", [S0]) },
    {   s(Stack0, Ts) = S0,
        append(Ts0, Ts1, Stack0),
        rule00(Ts2, Ts1),
        append(Ts0, Ts2, Stack),
        S = s(Stack, Ts)
    }.

accept00 --> state(s(_, [])).



/*
E -> 2E2
E -> 3E3
E -> 4
 */

rule1([s], [2, e, 2]).
rule1([s], [3, e, 3]).
rule1([s], [4]).

run1 --> reduce1, run1.
run1 --> shift1, run1.
run1 --> accept1.

shift1 --> state(S0, S),
    { format("shift: ~q\n", [S0]) },
    {   s(Stack0, [T|Ts]) = S0,
        append(Stack0, [T], Stack),
        S = s(Stack, Ts)
    }.

reduce1 --> state(S0, S),
    { format("reduce: ~q\n", [S0]) },
    {   s(Stack0, Ts) = S0,
        append(Ts0, Ts1, Stack0),
        rule(Ts2, Ts1),
        append(Ts0, Ts2, Stack),
        S = s(Stack, Ts)
    }.

accept1 --> state(s(_, [])).

/* Source: https://en.wikipedia.org/wiki/Shift-reduce_parser#Grammars
A <- id = S
S <- S + P
S <- P
P <- P * V
P <- V
V <- int
V <- id
 */

rule_w([a(A)], [id(B), =, s(C)], X) :-
    dif(X, +),
    A = (B = C).
rule_w([s(A)], [s(B), +, p(C)], X) :-
    dif(X, *),
    A = (B + C).
rule_w([s(A)], [p(A)], X) :-
    dif(X, *).
rule_w([p(A)], [p(B), *, v(C)], _) :-
    A = (B * C).
rule_w([p(A)], [v(A)], _).
rule_w([v(A)], [int(A)], _).
rule_w([v(A)], [id(A)], X) :-
    dif(X, =).

/* This also doesn't work. TODO: Understand why.
rule_w([a(A)], [id(B), =, s(C)]) :-
    A = (B = C).
% rule_w([s(A)], [s(B), +, p(C)]). % ordines bug
rule_w([s(A)], [s(B), +, p(C)]) :-
    A = (B + C).
rule_w([s(A)], [p(A)]).
rule_w([p(A)], [p(B), *, id(C)]) :-
    A = (B * C).
rule_w([p(A)], [p(B), *, int(C)]) :-
    A = (B * C).
% rule_w([p(A)], [v(A)]).
% rule_w([p(A)], [id(A)]).
rule_w([p(A)], [int(A)]).
% rule_w([v(A)], [int(A)]).
% rule_w([v(A)], [id(A)]).
% */

run_w --> reduce_w, run_w, !.
run_w --> shift_w, run_w, !.
run_w --> accept_w.

shift_w --> state(S0, S),
    {   s(Stack0, [T|Ts]) = S0,
        append(Stack0, [T], Stack),
        S = s(Stack, Ts)
    },
    { format("shift: ~q\n", [S]) }.

reduce_w --> state(S0, S),
    {   s(Stack0, Ts) = S0,
        append(Ts0, Ts1, Stack0),
        (   Ts = [] ->
            true
        ;   Ts = [T|_]
        ),
        rule_w(Ts2, Ts1, T),
        append(Ts0, Ts2, Stack),
        S = s(Stack, Ts)
    },
    { format("reduce: ~q\n", [S]) }.

accept_w --> state(s(_, [])).
% ?- phrase(run_w, [s([], [int(1), +, int(2), +, int(3)])], [S]).
% ?- phrase(run_w, [s([], [id(a), =, id(b), +, id(c), *, int(2)])], [S]).
