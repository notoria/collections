:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].
% state(S0, S), [S] --> [S0, S].

/*
    S --> A$
    A --> Aa
    A --> b
*/

reduce --> state(s(Ts, [a, a(As0, [a|As])|Ss]), s(Ts, [a(As0, As)|Ss])).
reduce --> state(s(Ts, [b|Ss]), s(Ts, [a([b|As], As)|Ss])).
shift --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
accept --> state(s([], [a(As, [])]), s([], [a(As)])).
print --> state(s(Ts, Ss)), { format("~q ~q\n", [Ts, Ss]) }.

t(T) --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
r(0) --> state(s(Ts, [a, a(As0, [a|As])|Ss]), s(Ts, [a(As0, As)|Ss])).
r(1) --> state(s(Ts, [b|Ss]), s(Ts, [a([b|As], As)|Ss])).

% reduce --> state(s(Ts, [a, 'A'|Ss]), s(Ts, ['A'|Ss])).
% reduce --> state(s(Ts, [b|Ss]), s(Ts, ['A'|Ss])).
% shift --> state(s([T|Ts], Ss), s(Ts, [T|Ss])).
% accept --> state(s([], [_])).

parse --> accept, !.
parse --> reduce, !, parse.
parse --> shift, !, parse.

parse_(Cs, Ts) :-
    phrase(s0, [s(Cs, [])], [s([], [a(Ts)])]).

/*
    S --> .A$
    A --> .Aa
    A --> .b
*/
s0 --> t('b'), s2, s1.

/*
    S --> A.$
    A --> A.a
*/
s1 --> accept, !.
s1 --> t('a'), !, s3, s1.

/*
    A --> b.
*/
s2 --> r(1).

/*
    A --> Aa.
*/
s3 --> r(0).

% ?- S0 = [s("baa", [])|_], S = [_], phrase(s0, S0, S), maplist(portray_clause, S0).
