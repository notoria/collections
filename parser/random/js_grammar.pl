:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

% No more input and one element on the stack.
($) --> state(s([], [_])).
t(G) --> phrase(G).
% t(T) --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
print --> state(s(Ts, Ss)), { format("~q ~q\n", [Ts, Ss]) }.
print(Str) --> state(s(Ts, Ss)), { format("~s ~q ~q\n", [Str, Ts, Ss]) }.

% start --> value, $ .
% % Json array and number.
% value --> t(number).
% value --> array.
% array --> t(open), t(close).
% array --> t(open), elements, t(close).
% elements --> value.
% elements --> elements, t(comma), value.

la([T]) --> state(s([T|_], _)).
la([]) --> state(s([], _)).

number --> state(s([n(N)|Ts], Ss), s(Ts, [n(N)|Ss])).
open --> state(s([open|Ts], Ss), s(Ts, [open|Ss])).
close --> state(s([close|Ts], Ss), s(Ts, [close|Ss])).
comma --> state(s([comma|Ts], Ss), s(Ts, [comma|Ss])).

% r(number) --> state(s(_, [n(_)|_])). % A terminal cannot be reduced.
% r(number) --> state(s(Ts, [n(N)|Ss]), s(Ts, [n(N)|Ss])).
r(array) --> state(s(Ts, [close, open|Ss]), s(Ts, [a([])|Ss])), !.
r(array) --> state(s(Ts, [close, e(Vs, [])|Ss]), s(Ts, [a(Vs)|Ss])), !.
r(value) --> state(s(Ts, [n(V)|Ss]), s(Ts, [v(V)|Ss])), !.
r(value) --> state(s(Ts, [a(V)|Ss]), s(Ts, [v(V)|Ss])), !.
r(elements) --> state(s(Ts, [v(V), open|Ss]), s(Ts, [e([V|Vs], Vs)|Ss])), !.
r(elements) -->
    state(s(Ts, [v(V), comma, e(Vs0, [V|Vs])|Ss]), s(Ts, [e(Vs0, Vs)|Ss])), !.
    % state(S0, S),
    % {   s(Ts, [v(V), comma, e(Vs0, [V|Vs])|Ss]) = S0,
    %     S = s(Ts, [e(Vs0, Vs)|Ss])
    % }, !.

accept --> state(s([], [v(_)])).

shift --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).

reduce --> r(_).

parse --> accept, !.
parse --> reduce, !, parse.
parse --> shift, !, parse.

% start --> *, value, $ .

% value --> *, t(number), $ .
s0 --> t(number), !, s1, s3.
% value --> *, array, $ .
% array --> *, t(open), t(close), $ .
% array --> *, t(open), elements, t(close), $ .
s0 --> t(open), !, s2, s4, s3.

% value --> t(number), * .
s1 --> [].

% start --> array.
% array --> t(open), *, t(close).
% array --> t(open), elements, *, t(close).
s2 --> t(close), !, s6.
% value --> *, t(number).
s2 --> t(number), !, s7, s8.
% array --> t(open), *, elements, t(close).
% array --> *, t(open), t(close).
% array --> *, t(open), elements, t(close).
s2 --> t(open), !, s2, s4, print, s7, print, s8, print.

% start --> value, *, $ .
s3 --> r(value), s5.

% array --> open, close, * .
% array --> open, elements, close, * .
s4 --> r(array).

% start --> value, $, * .
s5 --> ($) .

% array --> open, close, * .
s6 --> []. % Do nothing.

% value --> t(number), * .
s7 --> r(value).

s8 --> r(elements), t(close), !, s9.
s8 --> r(elements), t(comma), !, s10, s8.

% array --> open, elements, close, * .
s9 --> []. % Do nothing.

s10 --> t(number), !, s1, s11, s8.
s10 --> t(open), !, s2, s4, s11.

s11 --> r(value).
