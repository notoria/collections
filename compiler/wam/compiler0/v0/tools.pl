:- library("dcg").
:- library("list").
:- library("reif").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

% Test:
% ?- T = p(Z,h(Z,W),f(W)), phrase(post_order(T), Ts).

post_order(T, Ts) :-
    phrase(post_order(T), Ts0),
    list_append(Ts, [_], Ts0).

post_order(T) -->
    { variable(T) }, !, [T].
post_order(T) -->
    { atomic(T) }, !, [T].
post_order(T) -->
    { compound(T) }, !, { T =.. [_|Ts] }, map(post_order, Ts), [T].


% Test:
% ?- T = p(f(X),h(Y,f(a)),Y), phrase(pre_order(T), Ts).

pre_order(T, Ts) :-
    phrase(pre_order(T), [_|Ts]).

pre_order(T) -->
    { variable(T) }, !, [T].
pre_order(T) -->
    { atomic(T) }, !, [T].
pre_order(T) -->
    { compound(T) }, !, [T], { T =.. [_|Ts] }, map(pre_order, Ts).

pair_key_value(K-V, K, V).

index(Es0, Es) :-
    phrase(foldl('@index', Es0, 0, _), Es).

'@index'(E, I0, I) -->
    [I0-E],
    { succ(I0, I) }.

:- library("format").
