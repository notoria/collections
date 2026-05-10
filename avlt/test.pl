:- library("avlt").
:- library("dcg").
:- library("list").
:- library("format").


key(K, _) --> [K].
value(_, V) --> [V].
entry(K, V) --> [K-V].

lr(L, R, L, R).
rl(L, R, R, L).

pre(S_4, KV__2, T) -->
    { avlt_empty(T, Truth) },
    '@pre'(Truth, S_4, KV__2, T).

'@pre'( true, _S_4, _KV__2, _) --> [].
'@pre'(false, S_4, KV__2, T) -->
    { avlt_kvlr(T, K, V, L, R), call(S_4, L, R, T0, T1) },
    call(KV__2, K, V),
    pre(S_4, KV__2, T0),
    pre(S_4, KV__2, T1).

in(S_4, KV__2, T) -->
    { avlt_empty(T, Truth) },
    '@in'(Truth, S_4, KV__2, T).

'@in'( true, _S_4, _KV__2, t) --> [].
'@in'(false, S_4, KV__2, t(T)) -->
    { avlt_kvlr(T, K, V, L, R), call(S_4, L, R, T0, T1) },
    in(S_4, KV__2, T0),
    call(KV__2, K, V),
    in(S_4, KV__2, T1).

post(S_4, KV__2, T) -->
    { avlt_empty(T, Truth) },
    '@post'(Truth, S_4, KV__2, T).

'@post'( true, _S_4, _KV__2, t) --> [].
'@post'(false, S_4, KV__2, t(T)) -->
    { avlt_kvlr(T, K, V, L, R), call(S_4, L, R, T0, T1) },
    post(S_4, KV__2, T0),
    post(S_4, KV__2, T1),
    call(KV__2, K, V).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

lvl(S_4, KV__2, T) -->
    foldl('@lvl'(S_4, KV__2), [T|Ts], Ts, []), !.

'@lvl'(S_4, KV__2, T, Ts0, Ts) -->
    { avlt_empty(T, Truth) },
    '@lvl'(Truth, S_4, KV__2, T, Ts0, Ts).

'@lvl'( true, _S_4, _KV__2, _, Ts, Ts) --> [].
'@lvl'(false, S_4, KV__2, T, [T0,T1|Ts], Ts) -->
    { avlt_kvlr(T, K, V, L, R), call(S_4, L, R, T0, T1) },
    call(KV__2, K, V).

lvl(T, Es) :-
    list_element([lr,rl], S_4),
    phrase(lvl(S_4, key, T), Es).

permutation(Es0, Es) :-
    list_equisized(Es0, Es),
    list_foldl(list_select, Es, Es0, []).

order(Es, T0, T) :-
    permutation(Es, Fs),
    list_foldl(
        call, [list_foldl(avlt_push, Fs),lvl], T0, Gs
    ),
    list_foldl(
        call, [list_foldl(avlt_push, Gs),lvl], T0, Hs
    ),
    list_foldl(avlt_push, Hs, T0, T).

test_permutation :-
    between(0, 8, N),
    list_length(Es, N),
    Es = [0|_],
    list_chain(succ, Es),
    avlt_empty(T0),
    findall(T, order(Es, T0, T), Ts0),
    '$sort'(@<, Ts0, Ts),
    list_length(Ts0, Tn0),
    list_length(Ts, Tn),
    portray_clause(user_error, [N,Tn0,Tn]),
    false.

op(insert(E), s(Es0,T0), s(Es,T)) :-
    list_select(E, Es0, Es),
    avlt_insert(E, E, T0, T).
op(remove(_W,_S,E), s(Es,T0), s([E|Es],T)) :-
    avlt_element(key, in, lr, T0, E),
    avlt_remove(E, E, T0, T).

test_operation :-
    between(0, 8, N),
    portray_clause(user_error, N),
    between(0, N, Len),
    list_length(Es, Len),
    Es = [0|_],
    list_chain(succ, Es),
    avlt_empty(T0),
    list_equisized(Es, As),
    list_foldl(op, As, s(Es,T0), s(_,T)),
    % portray_clause(user_error, N-As),
    \+ avlt(T),
    portray_clause(user_error, As),
    false.

avlt_push(V, T0, T) :-
    avlt_insert(V, V, T0, T).

draw(t) --> [].
draw(t(K,_,H,L,R)) -->
    draw(n(K,H), L),
    draw(n(K,H), R),
    draw(L),
    draw(R).

draw(_K, t) --> [].
draw(K, t(K0,_V,H,_L,_R)) --> [K-n(K0,H)].

output(So, N0-N) :-
    number_chars(N0, Cs0),
    number_chars(N, Cs),
    list_map(
        list_map('$stream_put'(char, So)), ["  """,Cs0,""" -> """,Cs,""";\n"]
    ).
    % '$write_atomic'(So, '  '),
    % '$write_atomic'(So, '"'),
    % write_to_stream(So, [ops(true)], N0),
    % '$write_atomic'(So, '"'),
    % '$write_atomic'(So, ' -> '),
    % '$write_atomic'(So, '"'),
    % write_to_stream(So, [ops(true)], N),
    % '$write_atomic'(So, '"'),
    % '$write_atomic'(So, ';\n').

test_output :-
    % call_nth(repeat, N),
    % between(8, 9, N),
    N = 9,
    portray_clause(user_error, N),
    list_length(Es0, N),
    Es0 = [0|_],
    list_chain(succ, Es0),
    % Nth = 849,
    call_nth(permutation(Es0, Es), Nth), Nth = Nth,
    % portray_clause(user_error, Nth),
    list_append([Fs0,Fs1,Fs2,Fs], Es),
    avlt_empty(T0),
    list_foldl(
        call,
        [   avlt_push(Fs0),
            avlt_remove_minimum(K0, _),
            avlt_push(Fs1),
            avlt_remove_minimum(K1, _),
            avlt_push(Fs2),
            avlt_remove_minimum(_K2, _),
            avlt_push(Fs),
            avlt_remove_minimum(K, _)
        ],
        T0,
        T
    ),
    % list_foldl(avlt_push, Es, T0, T1),
    % avlt_remove_minimum(K, _, T1, T),
    \+ avlt(T),
    '$halt'(3),
    % Output.
    phrase(draw(_T1), Nodes1),
    % '$write_atomic'(user_output, '// next\n'),
    list_map('$write_atomic'(user_output), ['// next ',K0,' ',K1,' ',K,'\n']),
    '$write_atomic'(user_output, 'digraph {\n'),
    list_map(output(user_output), Nodes1),
    '$write_atomic'(user_output, '}\n'),
    '$flush_stream'(user_output),
    phrase(draw(T), Nodes),
    % '$write_atomic'(user_output, '// next\n'),
    list_map('$write_atomic'(user_output), ['// next ',K0,' ',K1,' ',K,'\n']),
    '$write_atomic'(user_output, 'digraph {\n'),
    list_map(output(user_output), Nodes),
    '$write_atomic'(user_output, '}\n'),
    '$flush_stream'(user_output),
    false.
