tree(S, T) :-
    '@tree'(T, S, 0).

'@tree'(_, S, S).
'@tree'(t(L,R), S0, S) :-
    succ(S1, S0),
    '@tree'(L, S1, S2),
    '@tree'(R, S2, S).
