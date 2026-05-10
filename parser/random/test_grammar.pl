:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].


% No more input and one element on the stack.
($) --> state(s([], [e(_)])).
% t(G) --> phrase(G).
t(T) --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
print --> state(s(Ts, Ss)), { format("~q ~q\n", [Ts, Ss]) }.
print(Str) --> state(s(Ts, Ss)), { format("~s ~q ~q\n", [Str, Ts, Ss]) }.


% id --> state(s([id|Ts], Ss), s(Ts, [id|Ss])).
% open --> state(s([open|Ts], Ss), s(Ts, [open|Ss])).
% close --> state(s([close|Ts], Ss), s(Ts, [close|Ss])).
% (+) --> state(s([+|Ts], Ss), s(Ts, [+|Ss])).
% (*) --> state(s([*|Ts], Ss), s(Ts, [*|Ss])).


r(e0) --> state(s(Ts, [t(A1), +, e(A0)|Ss]), s(Ts, [e(e(A0)+t(A1))|Ss])), !.
r(e1) --> state(s(Ts, [t(A)|Ss]), s(Ts, [e(t(A))|Ss])), !.

r(f0) --> state(s(Ts, [close, e(A), open|Ss]), s(Ts, [f(e(A))|Ss])), !.
r(f1) --> state(s(Ts, [id|Ss]), s(Ts, [f(id)|Ss])), !.

r(t0) --> state(s(Ts, [f(A1), *, t(A0)|Ss]), s(Ts, [t(t(A0)*f(A1))|Ss])), !.
r(t1) --> state(s(Ts, [f(A)|Ss]), s(Ts, [t(f(A))|Ss])), !.


s0 --> t(id), !, s5, s3, s2, s1.
s0 --> t(open), !, s4, s3, s2, s1.

s1 --> ($), !. % E' --> E.
s1 --> t(+), !, s6, ($). % FIXME.

s2 --> t(*), !, s7, s2.
s2 --> r(e1), !. % E --> T.

s3 --> r(t1). % T --> F.

s4 --> t(id), !, s5, s3, s2, s8.
s4 --> t(open), !, s4, s3, s2, s8.

s5 --> r(f1). % F --> id.

s6 --> t(id), !, s5, s3, s9.
s6 --> t(open), !, s4, print("s6"), s3, s9.

s7 --> t(open), !, s4, s10.
s7 --> t(id), !, s5, s10.

s8 --> t(close), !, s11.
s8 --> t(+), !, print, s6, s11. % ?

s9 --> t(*), !, s7.
s9 --> r(e0), !. % E --> E + T.

s10 --> r(t0). % T --> T * F.

s11 --> r(f0). % F --> (E).
