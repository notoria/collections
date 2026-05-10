:- library("format").
% :- library("dcg").
% :- library("list").
:- include("Bend/lc").


% map(G__1, []) --> [].
% map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


l2i(E, n(V,Ns)) :-
    phrase('@l2i'(E, V, [], []), Ns).

'@l2i'(v(N), V0, Vs0, Vs) -->
    {   list_length(Ws0, N),
        list_append(Ws0, [V1|Ws1], Vs0),
        list_append(Ws0, [V|Ws1], Vs)
    },
    [V1=dup(V0,V)].
'@l2i'(l(E), V0, Vs0, Vs) -->
    [V0=con(V1,V)],
    '@l2i'(E, V, [V1|Vs0], [W|Vs]),
    [W=eps].
'@l2i'(a(E,A), V0, Vs0, Vs) -->
    [V1=con(V,V0)],
    '@l2i'(E, V1, Vs0, Vs1),
    '@l2i'(A, V, Vs1, Vs).

i2l(N, E) :-
    copy(N, n(V,Ns)),
    once(list_map('@udup', Ns)),
    '$unique_variables'(V+Ns, Vs),
    '@i2l'(Vs, Ns, V, E, []), !.
i2l(N, E) :-
    copy(N, n(V,Ns0)),
    list_foldl(list_select,[_0=con(_1,_2),_1=dup(A,C),_2=dup(B,D)], Ns0, Ns1),
    i2l(n(V,[_0=dup(_1,_2),_1=con(A,B),_2=con(B,D)|Ns1]), E).

'@i2l'(Ts, Ns, V, _, Vss) :-
    false,
    [0|_] = Ts,
    list_chain(succ, Ts),
    portray_clause(user_error, [Ts,V,Ns,Vss]),
    false.
'@i2l'(_, Ns, V, _, Vss) :-
    false,
    list_split(Vss, _, [Vs,Ws]),
    '$unique_variables'(Vs+Ws, Xs0),
    list_append(Vs, Ws, Xs),
    Xs0 \== Xs,
    halt(2).
'@i2l'(_, Ns, V, v(N), Vss) :-
    list_nth0(N, Vss, W),
    % list_nth0(N, Vss, Vs),
    % list_element(Vs, W),
    W == V, !.
'@i2l'(Ts, Ns0, V, l(E), Vss0) :-
    list_select(W=con(A,B), Ns0, Ns), W == V,
    % Ns0 = Ns, list_element(Ns, W=con(A,B)), W == V,
    % '@i2l_v'(Ns, A, Vs, []),
    % Vs = [A],
    '@add_v'(A, Vss0, Vss),
    % '@i2l'(Ts, Ns, B, E, [Vs|Vss0]).
    '@i2l'(Ts, Ns, B, E, Vss).
'@i2l'(Ts, Ns0, V, a(M,N), Vss) :-
    list_select(A=con(B,W), Ns0, Ns), W == V,
    % Ns0 = Ns, list_element(Ns, A=con(B,W)), W == V,
    '@i2l'(Ts, Ns, A, M, Vss),
    '@i2l'(Ts, Ns, B, N, Vss).

'@i2l_v'(Ns, V, [V|Vs0], Vs) :-
    true,
    list_element(Ns, W=dup(A,B)), W == V, !,
    '@i2l_v'(Ns, A, Vs0, Vs1),
    '@i2l_v'(Ns, B, Vs1, Vs).
'@i2l_v'(Ns, V, [V|Vs], Vs).

'@add_v'(V, Vs0, Vs) :-
    '$unique_variables'(V+Vs0, Vs1),
    list_equisized(Vs0, Vs1), !,
    Vs = Vs0.
'@add_v'(V, Vs, [V|Vs]).

'@udup'(A=dup(A,A)).
'@udup'(_).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0,S].

% rule(con(A,B), con(B,A)) --> []. % Yves Lafont (1997)
rule(con(A,B), con(A,B)) --> []. % Damiano Mazza (2006)
rule(con(A,B), dup(C,D)) --> [A=dup(E,F),B=dup(G,H),C=con(E,G),D=con(F,H)].
rule(dup(A,B), dup(A,B)) --> [].
rule(dup(A,B), eps) --> [A=eps,B=eps].
rule(con(A,B), eps) --> [A=eps,B=eps].
rule(eps, eps) --> [].

optimize(n(V,N0), n(V,N)) :-
    '@optimize'(N0, N).

'@optimize'(Ns0, Ns) :-
    '@optimize0'(Ns0, Ns1), !,
    '@optimize'(Ns1, Ns).
'@optimize'(Ns, Ns).

'@optimize0'(Ns0, Ns) :-
    list_foldl(list_select, [A=dup(B,C),D=eps], Ns0, Ns),
    list_element([B-C,C-B], V-W), V == D, !,
    W = A.

ireduce(n(V,N0), n(V,N)) -->
    state(N0),
    ireduce(V),
    state(N).

ireduce(V) -->
    { false },
    state(N),
    { portray_clause(user_error, V-N), false }.
ireduce(_) -->
    state(S0),
    { \+ '@ireduce'(S0, _) }, !.
ireduce(A) -->
    state(S0, S),
    { '@ireduce'(S0, S) },
    ireduce(A).

'@ireduce'(S0, S) :-
    list_split(S0, S1, [V0=M0,V1=M1]), V0 == V1,
    list_element([M0-M1,M1-M0], N0-N1),
    phrase(rule(N0, N1), S, S1).

ire(N0, N, Ns, E) :-
    % countall(phrase(ireduce(N0, _), _, [_]), Nn), portray_clause(user_error, Nn),
    phrase(ireduce(N0, N), Ns, [_]),
    i2l(N, E).

test :-
    false,
    between(0, 8, S),
    portray_clause(user_output, S),
    call_nth(blc_sized(S, E0), Nth),
    type(E0, T),
    l2i(E0, N0),
    optimize(N0, N1),
    % copy(N0, N1),
    i2l(N1, E1),
    dif(E0, E1),
    portray_clause(user_output, S-Nth-E0-E1),
    halt(1).
test :-
    false,
    between(0, 8, S),
    portray_clause(user_output, S),
    call_nth(blc_sized(S, E0), Nth),
    type(E0, T),
    l2i(E0, N0),
    optimize(N0, N1),
    % copy(N0, N1),
    \+ i2l(N1, E1),
    portray_clause(user_output, S-Nth-E0),
    halt(1).
test :-
    % false,
    % E0 = l(v(0)),
    % E0 = a(l(v(0)),l(v(0))),
    % Nth = 9,
    between(0, 8, S),
    % portray_clause(user_error, S),
    % S = 10, Nth = 36758345,
    % S = 9, Nth = 222045,
    % S = 8, Nth = 209252, E=l(l(a(v(1),a(v(0),l(a(v(2),v(0))))))),
    S = 8, Nth = 382284, E=l(v(0)),
    % S = 7, Nth = 18612,
    % S = 6, Nth = 3366,
    call_nth(blc_sized(S, E0), Nth),
    type(E0, T),
    % portray_clause(user_error, S-Nth-E0-T),
    l2i(E0, N0),
    l2i( E,  _N0), optimize(_N0, N),
    optimize(N0, N1),
    % copy(N0, N1),
    \+ ire(N1, _, _, _),
    % E = E0,
    phrase(ireduce(N1, N2), Ns, [_]),
    portray_clause(user_output, N2-Ns),
    % execute_cleanup((once(i2l(N, E)), OK=true), (OK=false, writeq(bad), nl)),
    % list_chain(reduce, [E0|Es]),
    % list_last(Es, F), \+ reduce(F, _),
    % E = F,
    % dif(F, E),
    portray_clause(user_output, S-Nth-E0-N1),
    portray_clause(user_output, S-Nth-E-N2),
    portray_clause(user_output, S-Nth-E-N),
    % writeq(F), nl,
    phrase(print(E0), Cs0),
    phrase(print(E), Cs),
    % phrase(print(F), Ds),
    So = user_output,
    list_map(list_map(put_char(So)), [Cs0,"-",Cs]), nl,
    '$stream_flush'(So),
    n(_N2,Gs2) = N2, list_map(call, Gs2), portray_clause(user_output, _N2),
    n(_N,Gs) = N, list_map(call, Gs), portray_clause(user_output, _N),
    % halt(1),
    false.
