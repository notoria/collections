:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists), [append/2, append/3, member/2]).

:- use_module(lexer).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

accept --> state(s([], [term(_)])).

/*
    S --> T(_)
    T(0) --> A(0)
    T(1201) --> A(p), {p > 0}
    T(p) --> L(q), {q <= p}
    T(p) --> T(q) O(p, xfy) T(r), {q < p, r <= p}
    L(p) --> T(q), {q < p}
    L(p) --> T(q) O(P, xfx) T(r), {q < p, r < p}
    L(p) --> L(q) O(P, yfx) T(r), {q < p, r < p}
    O(p, s) --> A(p), {p > 0, s}
*/

/*
    S --> .T(_)
    T(0) --> .A(0)
    T(1201) --> .A(p), {p > 0}
    T(p) --> .L(q), {q <= p}
    T(p) --> .T(q) O(p, xfy) T(r), {q < p, r <= p}
    L(p) --> .T(q), {q < p}
    L(p) --> .T(q) O(P, xfx) T(r), {q < p, r < p}
    L(p) --> .L(q) O(P, yfx) T(r), {q < p, r < p}
*/

s0 --> t(atom(0)), !, s.
s0 --> t(atom(P)), { P > 0 }, !, s.

/*
    S --> T(_).
    T(p) --> T(q) .O(p, xfy) T(r), {q < p, r <= p}
    L(p) --> T(q), {q < p}.
    O(p, s) --> .A(p), {p > 0, s}
*/
s1 --> accept, !.
s1 --> t(atom(P)), { P > 0 }, !, s.
s1 --> r(l), !.

/*
    T(0) --> A(0).
*/
s2 --> r(t).

/*
    T(1201) --> .A(p), {p > 0}
*/
s3 --> r(t).

/*
    % can not reduce since it depends on what comes next.
    T(p) --> L(q), {q <= p}.
    % L(p) --> L(q) .O(P, yfx) T(r), {q < p, r < p}
*/
s4 --> r(t).

/*
    T(p) --> T(q) .O(p, xfy) T(r), {q < p, r <= p}
*/
s5 --> t(op(_, xfy)), !, s.

/*
    L(p) --> L(q) .O(P, yfx) T(r), {q < p, r < p}
*/
s6 --> t(op(_, yfx)), !, s.
