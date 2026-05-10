:- include("blc").

'@ksubstitute_variable'(>, _, _, v(I), v(I)).
'@ksubstitute_variable'(=, Env, L, v(I0), E) :-
    '$integer_add'(L, I, I0),
    % I = I0, % Wrong
    '$list_skip_max'(I, I, Env, [E0-Env0|_]),
    % phrase_to_stream((print(E0), " ", '@portray_clause'(Env0)), user_error), '$stream_flush'(user_error),
    ksubstitute(Env0, 0, E0, E).
    % E = E0.
'@ksubstitute_variable'(<, Env, L, v(I0), E) :-
    '$integer_add'(L, I, I0),
    % I = I0, % Wrong
    '$list_skip_max'(I, I, Env, [E0-Env0|_]),
    % phrase_to_stream((print(E0), " ", '@portray_clause'(Env0)), user_error), '$stream_flush'(user_error),
    ksubstitute(Env0, 0, E0, E).

ksubstitute(Env, L, v(I0), E) :-
    term_compare(O, L, I0),
    % portray_clause(user_error, [O,Env,L,v(I0)]),
    '@ksubstitute_variable'(O, Env, L, v(I0), E).
    % '$integer_add'(L, I0, I),
    % '$list_skip_max'(I, I, Env, [E0-Env0|_]),
    % ksubstitute(Env0, 0, E0, E).
ksubstitute(Env, L0, l(E0), l(E)) :-
    succ(L0, L),
    ksubstitute(Env, L, E0, E).
ksubstitute(Env, L, a(E0,A0), a(E,A)) :-
    ksubstitute(Env, L, E0, E),
    ksubstitute(Env, L, A0, A).

% Source: https://arxiv.org/abs/1802.00640v5
krivine0(M0, M) :-
    '@krivine0'([M0-[]], [M1-Env]),
    ksubstitute(Env, 0, M1, M).

'@krivine0'(S0, S) :-
    '@k'(S0, S1), !,
    '@krivine0'(S1, S).
'@krivine0'(S, S).

krivine1(M0, M) :-
    S0 = [M0-[]],
    foldl('@k', S0, S), \+ '@k'(S, _), !,
    % portray_clause(user_error, S),
    % [M-[]] = S.
    [M1-Env] = S, ksubstitute(Env, 0, M1, M).

'@k'([v(I)-Env0|Env], [C|Env]) :-
    '$list_skip_max'(I, I, Env0, [C|_]).
'@k'([l(M)-Env0,N-Env1|Env], [M-[N-Env1|Env0]|Env]).
'@k'([a(M,N)-Env0|Env], [M-Env0,N-Env0|Env]).

krivine2(L, M0, M) :-
    '@krivine2'(L, [M0-[]], [M1-Env]),
    ksubstitute(Env, 0, M1, M).

'@krivine2'(0, _, _) :-
    throw(limit).
'@krivine2'(L0, Q0, Q) :-
    succ(L, L0),
    '@k'(Q0, Q1), !,
    '@krivine2'(L, Q1, Q).
'@krivine2'(_, Q, Q).

krivine(M0, M) :-
    '@kinput'(M0, Q0),
    Q = s(_,[],_),
    '@krivine'(Q0, Q),
    % portray_clause(user_error, Q),
    % foldl('@kstep', Q0, Q),
    '@koutput'(Q, M).
% krivine(M0, M) :-
%     '@kinput'(M0, Q0),
%     Q = s(_,[],_),
%     foldl('@kstep', Q0, Q),
%     % list_foldl('@list_link'('@kstep'), Qs, Q0, Q),
%     \+ '@kstep'(Q, _),
%     '@koutput'(Q, M).

% '@krivine'(Q0, _) :-
%     Se = stream(2),
%     portray_clause(Se, Q0),
%     false,
%     '@koutput'(Q0, M0),
%     portray_clause(Se, M0),
%     phrase_to_stream((print(M0), "\n"), Se), '$stream_flush'(stream(2)),
%     % portray_clause(user_error, Cs0),
%     false.
'@krivine'(Q0, Q) :-
    '@kstep'(Q0, Q1), !,
    '@krivine'(Q1, Q).
'@krivine'(Q, Q).

'@kstep'(Q0, Q) :-
    '$term_arg0'(get, 0, Q0, M),
    '@kstep'(M, Q0, Q).

'@kstep'(v(I), s(v(I),S,E0), s(M,S,E)) :-
    % list_nth0(I, E0, M-E).
    '$list_skip_max'(I, I, E0, [M-E|_]).
'@kstep'(l(M), s(l(M),[NE|S],E), s(M,S,[NE|E])).
'@kstep'(a(M,N), s(a(M,N),S,E), s(M,[N-E|S],E)).

'@kinput'(M, s(M,[],[])).

'@koutput'(s(M0,[],E), M) :-
    % phrase_to_stream((print(M0), " ", '@portray_clause'(E)), user_error), '$stream_flush'(user_error),
    ksubstitute(E, 0, M0, M).
    % '@koutput'(M0, E, M).

'@koutput'(M, [], M).
'@koutput'(M, [N-E], T) :-
    '@koutput'(a(l(M),N), E, T).
