:- library("dcg").
:- library("list").
:- library("fold").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

bindings([]).
bindings([V|Vs]) :-
    list_split(Vs, Ws, Xs),
    list_map(=(V), Xs),
    % list_map(dif(V), Ws),
    bindings(Ws).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    solve//2.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(G, Es) :-
    '$istorage_reserve'(S),
    execute_cleanup('@mi'(S, G, Es), '$istorage_release'(S)).

'@mi'(S, G, true-Es) :-
    catch('@mi'(S, G), cut, false),
    '$istorage_list'(fifo, S, Es, []),
    '$istorage_clear'(S).
'@mi'(S, _, false-Es) :-
    '$istorage_list'(fifo, S, Es, []),
    '$istorage_clear'(S).
% '@mi'(S, G, Es) :-
%     '$istorage_release'(S),
%     false.

'@mi'(S, ?(N)) :-
    '$istorage_length'(S, L),
    '$istorage_insert'(S, L, N).
'@mi'(_, true) :-
    true.
'@mi'(_, false) :-
    false.
'@mi'(_, !) :-
    true.
'@mi'(_, !) :-
    throw(cut).
'@mi'(S, (G0,G)) :-
    '@mi'(S, G0),
    '@mi'(S, G).
'@mi'(S, (G0->G;_)) :-
    catch('@mi'(S, G0), cut, false), !,
    '@mi'(S, G).
'@mi'(S, (G;_)) :-
    G \= (_->_),
    '@mi'(S, G).
'@mi'(S, (_;G)) :-
    '@mi'(S, G).
'@mi'(S, (G0->G)) :-
    catch('@mi'(S, G0), cut, false), !,
    '@mi'(S, G).
'@mi'(S, once(G)) :-
    catch('@mi'(S, G), cut, false), !.

mi(?(N)) :-
    '$atomic'(N),
    '$write_atomic'(user_error, N),
    '$stream_flush'(user_error).
    % '$istorage_length'(S, L),
    % '$istorage_insert'(S, L, N).
mi(true) :-
    true.
mi(false) :-
    false.
mi(!) :-
    true.
mi(!) :-
    throw(cut).
mi((G0,G)) :-
    mi(G0),
    mi(G).
mi((G0->G;_)) :-
    catch(mi(G0), cut, false), !,
    mi(G).
mi((G;_)) :-
    G \= (_->_),
    mi(G).
mi((_;G)) :-
    mi(G).
mi((G0->G)) :-
    catch(mi(G0), cut, false), !,
    mi(G).
mi(once(G)) :-
    mi(G), !.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Body.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

body(S, G) :-
    phrase(body(G, S, 0), Vs),
    [0|_] = Vs,
    list_chain(succ, Vs).

body(?(E), S, S) --> [E].
body(true, S, S) --> [].
body(false, S, S) --> [].
body(!, S, S) -->
    % { false },
    [].
body((G0,G), S0, S) -->
    { succ(S1, S0) },
    body(G0, S1, S2),
    body(G, S2, S).
body((G0;G), S0, S) -->
    { succ(S1, S0) },
    body(G0, S1, S2),
    body(G, S2, S).
body((G0->G), S0, S) -->
    % { false },
    { succ(S1, S0) },
    body(G0, S1, S2),
    body(G, S2, S).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Transformation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Faster version.
t(G0, G) :-
    '$$optimize_body'(G0, G1),
    t(G1, G).
t(G0, G) :-
    \+ '$$optimize_body'(G0, _),
    G0 = G.

% Slow version.
% t(G0, G) :-
%     Gs0 = [_|_],
%     findall(G1, '$$optimize_body'(G0, G1), Gs0), !,
%     '$list_element'(Gs0, G1),
%     t(G1, G).
% t(G, G).

% t(G0, G) :-
%     foldl('$$optimize_body', G0, G1),
%     \+ '$$optimize_body'(G1, _),
%     G = G1.

transform(G0, G) :-
    '$optimize_body'(G0, G).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("log").

output(N, G) :-
    portray_clause(user_output, (test(N):-call(G))).
output(N, G) :-
    portray_clause(user_output, (test(N):-nl,G)).

% generate?
test :-
    % false,
    Size = 3,
    countall(body(Size, _), N),
    succ(N0, N),
    T0 = (?(_N):-write(_N)),
    portray_clause(user_output, T0),
    T1 = (test:-between(0,N0,K),?(K),between(0,3,I),test(K,I),false),
    portray_clause(user_output, T1),
    call_nth(body(Size, G0), M),
    succ(M0, M),
    transform(G0, G1),
    call_nth((list_element([G0,G1], G2),list_element([call(G2),G2], G)), I),
    succ(I0, I),
    T2 = (test(M0,I0):-nl,portray_clause(user_output, a(G)),G,nl),
    portray_clause(user_output, T2),
    false.
% ordines -t halt -l mi -g test > /tmp/test.pl
test :-
    false,
    Size = 4,
    countall(body(Size, _), N),
    portray_clause(user_error, count(N)),
    call_nth(body(Size, G0), Nth),
    log(user_error, 14, Nth, Nth-G0),
    findall(G, t(G0, G), Gs0),
    '$uniques'(Gs0, Gs),
    [_,_|_] = Gs,
    portray_clause(user_error, G0-Gs),
    false.
test :-
    false,
    Size = 4,
    countall(body(Size, _), N),
    portray_clause(user_error, count(N)),
    call_nth(body(Size, G0), Nth),
    log(user_error, 14, Nth, Nth-G0),
    transform(G0, G1),
    findall(s(G0,Es), mi(G0, Es), S0),
    findall(s(G1,Es), mi(G1, Es), S1),
    list_map(term_arg0(1), S0, E0),
    list_map(term_arg0(1), S1, E1),
    dif(E0, E1),
    portray_clause(user_output, [G0,G1]-[E0,E1]),
    false.
