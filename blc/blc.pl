:- library("fold").
:- library("dcg").
:- library("list").
:- flag(occurs_check, false).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

blc_lazy(_G__1, []) --> [].
blc_lazy(G__1, [E|Es]) --> call(G__1, E), blc_lazy(G__1, Es).

blc_identity(E) --> [E].


'@blc_count'(N0, N) --> { N0 == N }, !, "0".
'@blc_count'(N, N) --> "0".
'@blc_count'(N0, N) --> "1", { succ(N0, N1) }, '@blc_count'(N1, N).

blc_variable(N) --> "1", '@blc_count'(0, N).
blc_lambda(E) --> "00", blc_expr(E).
blc_application(E0, E1) --> "01", blc_expr(E0), blc_expr(E1).

% De Bruijn index.
blc_expr(v(N)) --> blc_variable(N).
blc_expr(l(E)) --> blc_lambda(E).
blc_expr(a(E0,E1)) --> blc_application(E0, E1).


:- library("reif").
'@blc_open'(>,  true).
'@blc_open'(=,  true).
'@blc_open'(<, false).

'@blc_open'(v(N), L, T) :-
    integer(N),
    N @>= 0,
    term_compare(O, N, L),
    '@blc_open'(O, T).
'@blc_open'(l(E), L0, T) :-
    succ(L0, L),
    '@blc_open'(E, L, T).
'@blc_open'(a(E,A), L, T) :-
    call(('@blc_open'(E, L) ; '@blc_open'(A, L)), T).

blc_open(E, T) :-
    '@blc_open'(E, 0, T).


% Local variable of the argument.
'@blc_shift'(_, >, v(N), v(N)).
% Global variable of the argument.
'@blc_shift'(M, =, v(N0), v(N)) :-
    '$integer_add'(M, N0, N).
% Global variable of the argument.
'@blc_shift'(M, <, v(N0), v(N)) :-
    '$integer_add'(M, N0, N).

%% Local variable of the argument.
%blc_shift(M, L, v(N0), v(N)) :-
%    N0 @< L, !,
%    N = N0.
%% Global variable of the argument.
%blc_shift(M, L, v(N0), v(N)) :-
%    N0 @>= L, !,
%    '$integer_add'(M, N0, N).
blc_shift(M, L, v(N0), v(N)) :-
    term_compare(O, L, N0),
    '@blc_shift'(M, O, v(N0), v(N)).
blc_shift(M, L0, l(E0), l(E)) :-
    succ(L0, L),
    blc_shift(M, L, E0, E).
blc_shift(M, L, a(E0,A0), a(E,A)) :-
    blc_shift(M, L, E0, E),
    blc_shift(M, L, A0, A).


% Local variable.
'@blc_substitute'(>, _, v(N), v(N)).
% Variable to substitute.
'@blc_substitute'(=, E0, v(N), E) :-
    blc_shift(N, 0, E0, E).
% Global variable.
'@blc_substitute'(<, _, v(N0), v(N)) :-
    succ(N, N0).

blc_substitute(Z, L, v(N), E) :-
    term_compare(R, L, N),
    '@blc_substitute'(R, Z, v(N), E).
blc_substitute(Z, L0, l(E0), l(E)) :-
    succ(L0, L),
    blc_substitute(Z, L, E0, E).
blc_substitute(Z, L, a(E0,A0), a(E,A)) :-
    blc_substitute(Z, L, E0, E),
    blc_substitute(Z, L, A0, A).


'@blc_reduce_application'(A0, v(N), a(v(N),A)) :-
    blc_reduce(A0, A).
'@blc_reduce_application'( A, l(E0), E) :-
    blc_substitute(A, 0, E0, E).
'@blc_reduce_application'( A, l(E0), a(l(E),A)) :-
    blc_reduce(E0, E).
'@blc_reduce_application'(A0, l(E), a(l(E),A)) :-
    blc_reduce(A0, A).
'@blc_reduce_application'( A, a(E1,A1), a(E,A)) :-
    blc_reduce(a(E1,A1), E).
'@blc_reduce_application'(A0, a(E1,A1), a(a(E1,A1),A)) :-
    blc_reduce(A0, A).

% blc_reduce(v(N), v(N)).
blc_reduce(l(E0), l(E)) :-
    blc_reduce(E0, E).
blc_reduce(a(E0,A0), E) :-
    '@blc_reduce_application'(A0, E0, E).


'@blc_eta'(>, v(N), v(N)).
'@blc_eta'(<, v(N0), v(N)) :-
    succ(N, N0).

% blc_eta(L, v(N0), v(N)) :-
%     L @< N0, !,
%     succ(N, N0).
% blc_eta(L, v(N), v(N)) :-
%     dif(L, N).
blc_eta(L, v(N0), v(N)) :-
    term_compare(O, L, N0),
    '@blc_eta'(O, v(N0), v(N)).
blc_eta(L0, l(E0), l(E)) :-
    succ(L0, L),
    blc_eta(L, E0, E).
blc_eta(L, a(E0,A0), a(E,A)) :-
    blc_eta(L, E0, E),
    blc_eta(L, A0, A).

blc_eta(v(N), v(N)).
blc_eta(l(a(E0,v(0))), E) :-
    blc_eta(0, E0, E1), !,
    E = E1.
    % blc_eta(E1, E).
blc_eta(l(E0), l(E)) :-
    blc_eta(E0, E).
blc_eta(a(E0,A0), a(E,A)) :-
    blc_eta(E0, E),
    blc_eta(A0, A).

% https://web.archive.org/web/20241118083658/https://www.itu.dk/%7Esestoft/papers/sestoft-lamreduce.pdf#page=5

'@blc_cbn0'(A0, v(N), a(v(N),A0)).
'@blc_cbn0'(A0, l(E0), E) :-
    blc_substitute(A0, 0, E0, E).
'@blc_cbn0'(A0, a(E1,A1), a(a(E1,A1),A0)).

blc_cbn0(v(N), v(N)).
blc_cbn0(l(E), l(E)).
blc_cbn0(a(E0,A0), E) :-
    blc_cbn0(E0, E1),
    if_(E0=E1, '@blc_cbn0'(A0, E0, E), E = a(E1,A0)).

'@blc_cbn'(A0, v(N), a(v(N),A0)).
'@blc_cbn'(A0, l(E0), E) :-
    blc_substitute(A0, 0, E0, E1),
    blc_cbn(E1, E).
'@blc_cbn'(A0, a(E1,A1), a(a(E1,A1),A0)).

% call by name (Weak Head Normal Form)
blc_cbn(v(N), v(N)).
blc_cbn(l(E), l(E)).
blc_cbn(a(E0,A0), E) :-
    blc_cbn(E0, E1),
    '@blc_cbn'(A0, E1, E).

'@blc_nor'(A0, v(N), a(v(N),A)) :-
    blc_nor(A0, A).
'@blc_nor'(A0, l(E0), E) :-
    blc_substitute(A0, 0, E0, E1),
    blc_nor(E1, E).
'@blc_nor'(A0, a(E1,A1), a(E,A)) :-
    blc_nor(a(E1,A1), E),
    blc_nor(A0, A).

% normal-order (Normal Form)
blc_nor(v(N), v(N)).
blc_nor(l(E0), l(E1)) :-
    blc_nor(E0, E1).
blc_nor(a(E0,A0), E) :-
    blc_cbn(E0, E1),
    '@blc_nor'(A0, E1, E).


'@@blc_reducer'(E0, E) :-
    blc_reduce(E0, E),
    dif(E0, E).

'@blc_reducer'(E0) -->
    findall(E, '@@blc_reducer'(E0, E)).

blc_reducer(Es0, Es) :-
    phrase(blc_lazy('@blc_reducer', Es0), Es).


'@blc_type'(Ts, v(N), T) :-
    N @>= 0,
    '$list_skip_max'(N, N, Ts, [T|_]),
    acyclic(T).
'@blc_type'(Ts, l(E), (Ta->Te)) :-
    '@blc_type'([Ta|Ts], E, Te).
'@blc_type'(Ts, a(E,A), Te) :-
    '@blc_type'(Ts, E, (Ta->Te)),
    '@blc_type'(Ts, A, Ta).

blc_type(E, T) :-
    '@blc_type'([], E, T).


blc_nat(N) :-
    variable(N), !,
    foldl('$integer_add'(1), 0, N).
blc_nat(N) :-
    integer(N),
    N @>= 0.


'@blc_size'(v(_), S, S).
'@blc_size'(l(E), S0, S) :-
    succ(S1, S0),
    '@blc_size'(E, S1, S).
'@blc_size'(a(E,A), S0, S) :-
    succ(S1, S0),
    '@blc_size'(E, S1, S2),
    '@blc_size'(A, S2,  S).

blc_size(E, S) :-
    blc_nat(S),
    '@blc_size'(E, S, 0).


'@blc_gen'(v(N), L, S, S) -->
    { succ(L0, L) },
    [integer_between(0, L0, N)].
'@blc_gen'(l(E), L0, S0, S) -->
    { succ(S1, S0), succ(L0, L) },
    '@blc_gen'(E, L, S1, S).
'@blc_gen'(a(E,A), L, S0, S) -->
    { succ(S1, S0) },
    '@blc_gen'(E, L, S1, S2),
    '@blc_gen'(A, L, S2,  S).

blc_gen(S, E) :-
    blc_nat(S),
    phrase('@blc_gen'(E, 0, S, 0), G_0s),
    list_map(call, G_0s).
