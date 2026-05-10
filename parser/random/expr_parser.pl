:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).


% The grammar doesn't seem to be LL.

expr --> expr, "+", term.
expr --> expr, "-", term.
expr --> term.

term --> "(", expr, ")".
term --> num.

num --> "0" | "1".


expr(E + T) --> expr(E), "+", term(T).
expr(E - T) --> expr(E), "-", term(T).
expr(T) --> term(T).

term(E) --> "(", expr(E), ")".
term(N) --> num(N).

num(0) --> "0".
num(1) --> "1".


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

parse(Ts, Cs0, Cs) :-
    phrase(state0, [s(Cs0, [])], [s(Cs, Ts)]).

loop(_) --> [].
loop(G) --> phrase(G), loop(G).

shift(G0, G) -->
    state(s(Cs0, Ts), s(Cs, [T|Ts])),
    { phrase(G0, Cs0, Cs) },
    phrase(G).

state0 --> state(S0, S),
    {   s(['('|Cs], Ts) = S0,
        S = s(Cs, Ts)
    },
    state1.
state0 --> state(S0, S),
    {   s(['0'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state2.
state0 --> state(S0, S),
    {   s(['1'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state3.

state1 --> state(S0, S),
    {   s(['('|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state1.
state1 --> state(S0, S),
    {   s(['0'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state2.
state1 --> state(S0, S),
    {   s(['1'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state3.

state2 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, [0|Ts])
    }.

state3 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, [1|Ts])
    }.

state4 --> state(S0, S),
    {   s(['+'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state9.
state4 --> state(S0, S),
    {   s(['-'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state10.

state5 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, Ts)
    }.

state6 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, Ts)
    }.

state7 --> state(S0, S),
    {   s(['+'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state9.
state7 --> state(S0, S),
    {   s(['-'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state10.
state7 --> state(S0, S),
    {   s([')'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state11.

state8 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, Ts)
    },
    state9.

state9 --> state(S0, S),
    {   s(['('|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state1.
state9 --> state(S0, S),
    {   s(['0'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state2.
state9 --> state(S0, S),
    {   s([')'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state3.

state10 --> state(S0, S),
    {   s(['('|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state1.
state10 --> state(S0, S),
    {   s(['0'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state2.
state10 --> state(S0, S),
    {   s([')'|Cs], Ts) = S0,
        S = s(Cs, Ts)
    }, !,
    state3.

state11 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, Ts)
    }.

state12 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, Ts)
    }.

state13 --> state(S0, S),
    {   s(Cs, Ts) = S0,
        S = s(Cs, Ts)
    }.
