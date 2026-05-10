:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).

% Source: `S13-lecture-03.ppt`

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].
% state(S0, S), [S] --> [S0, S].

/*
    S --> X$
    X --> (X)
    X --> ()
*/

print --> state(s(Ls, Ts)), { format("~q ~q\n", [Ls, Ts]) }.
reduce --> state(s(Ts, [']', X, '['|Ss]), s(Ts, [[X]|Ss])).
reduce --> state(s(Ts, [']', '['|Ss]), s(Ts, [[]|Ss])).
shift --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
accept --> state(s([], [_])).

t(T) --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
r(x0) --> state(s(Ts, [']', X, '['|Ss]), s(Ts, [[X]|Ss])).
r(x1) --> state(s(Ts, [']', '['|Ss]), s(Ts, [[]|Ss])).

% reduce --> state(s(Ts, [a, 'A'|Ss]), s(Ts, ['A'|Ss])).
% reduce --> state(s(Ts, [b|Ss]), s(Ts, ['A'|Ss])).
% shift --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
% accept --> state(s([], [_])).

parse --> accept, !.
parse --> reduce, !, parse.
parse --> shift, !, parse.

s0 --> t('['), s2, s1.

s1 --> accept.

s2 --> t('['), !, s2, s3.
s2 --> t(']'), !, s5.

s3 --> t(']'), s4.

s4 --> r(x0). % X --> [X].

s5 --> r(x1). % X --> [].
