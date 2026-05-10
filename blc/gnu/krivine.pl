%:- include("blc").

'@ksubstitute_variable'(>, _, _, v(I), v(I)).
'@ksubstitute_variable'(=, Env, L, v(I0), E) :-
    I is I0-L,
    list_skip(I, Env, [E0-Env0|_]),
    ksubstitute(Env0, 0, E0, E).
'@ksubstitute_variable'(<, Env, L, v(I0), E) :-
    I is I0-L,
    list_skip(I, Env, [E0-Env0|_]),
    ksubstitute(Env0, 0, E0, E).

ksubstitute(Env, L, v(I0), E) :-
    compare(O, L, I0),
    '@ksubstitute_variable'(O, Env, L, v(I0), E).
ksubstitute(Env, L0, l(E0), l(E)) :-
    succ(L0, L),
    ksubstitute(Env, L, E0, E).
ksubstitute(Env, L, a(E0,A0), a(E,A)) :-
    ksubstitute(Env, L, E0, E),
    ksubstitute(Env, L, A0, A).

% Source: https://arxiv.org/abs/1802.00640v5
krivine0(M0, M) :-
    S0 = [M0-[]],
    foldl('@k', S0, S1), \+ '@k'(S1, _), !,
    [M1-Env] = S1,
    ksubstitute(Env, 0, M1, M).

'@k'([v(I)-Env0|Env], [C|Env]) :-
    list_skip(I, Env0, [C|_]).
'@k'([l(M)-Env0,N-Env1|Env], [M-[N-Env1|Env0]|Env]).
'@k'([a(M,N)-Env0|Env], [M-Env0,N-Env0|Env]).

krivine(M0, M) :-
    '@kinput'(M0, Q0),
    Q = s(_,[],_),
    '@krivine'(Q0, Q),
    '@koutput'(Q, M).

'@krivine'(Q0, Q) :-
    '@kstep'(Q0, Q1), !,
    '@krivine'(Q1, Q).
'@krivine'(Q, Q).

'@kstep'(Q0, Q) :-
    arg(1, Q0, M),
    '@kstep'(M, Q0, Q).

'@kstep'(v(I), s(v(I),S,E0), s(M,S,E)) :-
    list_skip(I, E0, [M-E|_]).
'@kstep'(l(M), s(l(M),[NE|S],E), s(M,S,[NE|E])).
'@kstep'(a(M,N), s(a(M,N),S,E), s(M,[N-E|S],E)).

'@kinput'(M, s(M,[],[])).

'@koutput'(s(M0,[],E), M) :-
    ksubstitute(E, 0, M0, M).
