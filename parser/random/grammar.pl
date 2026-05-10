:- module(grammar, [$ //0]).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

% No more input and one element on the stack.
$ --> state(s([], [_])).
