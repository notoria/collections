:- library("avlt").
:- library("format").

level(_, _, L, R, T, s(Ks0,Ts0), s(Ks,Ts)) :-
    avlt_kvlr(L, LK, LL, LR),
    avlt_kvlr(R, RK, RL, RR),
    Ks0 = [LK,RK|Ks],
    list_append(Ts0, [LL,LR,RL,RR], [T|Ts]).

level(T, Es) :-
level(T, Es) :-
    avlt_empty(T, Truth),
    '@level'(Truth, T, Es).

'@level'( true, T, []).
'@level'(false, T, [K|Es]) :-
    avlt_kvlr(K, _, _, _),
    avlt_fold(T, Es, []).

test :-
    avlt_fold(level, T, Es, []).
