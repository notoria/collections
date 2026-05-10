:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

%dec0 --> state(_).
dec0 --> state(s(0)).
dec0 --> state(s(N0), s(N)),
    { N0 #> 0, N #= N0 - 1 },
    dec0.

compute(S0, S) :-
    phrase(dec0, [s(S0)], [s(S)]).
