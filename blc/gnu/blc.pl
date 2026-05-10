:- set_prolog_flag(double_quotes, chars).
term_expansion((:- include(Cs)), (:- include(A))) :-
    atom_chars(A, Cs).
:- include("list").


blc_lazy(_G__1, []) --> [].
blc_lazy(G__1, [E|Es]) --> call(G__1, E), blc_lazy(G__1, Es).

blc_any(E) --> [E].


% De Bruijn index.
blc_expr(v(N)) --> blc_variable(N).
blc_expr(l(E)) --> blc_lambda(E).
blc_expr(a(E0,E1)) --> blc_application(E0, E1).

blc_variable(N) --> "1", '@blc_count'(0, N).
blc_lambda(E) --> "00", blc_expr(E).
blc_application(E0, E1) --> "01", blc_expr(E0), blc_expr(E1).

'@blc_count'(N0, N) --> { N0 == N }, !, "0".
'@blc_count'(N, N) --> "0".
'@blc_count'(N0, N) --> "1", { succ(N0, N1) }, '@blc_count'(N1, N).


% Local variable of the argument.
'@blc_shift'(_, >, v(N), v(N)).
% Global variable of the argument.
'@blc_shift'(M, =, v(N0), v(N)) :-
    N is M+N0.
% Global variable of the argument.
'@blc_shift'(M, <, v(N0), v(N)) :-
    N is M+N0.

blc_shift(M, L, v(N0), v(N)) :-
    compare(O, L, N0),
    '@blc_shift'(M, O, v(N0), v(N)).
blc_shift(M, L0, l(E0), l(E)) :-
    succ(L0, L),
    blc_shift(M, L, E0, E).
blc_shift(M, L, a(E0,A0), a(E,A)) :-
    blc_shift(M, L, E0, E),
    blc_shift(M, L, A0, A).

blc_substitute(Z, L, v(N), E) :-
    compare(O, L, N),
    '@blc_substitute'(O, Z, v(N), E).
blc_substitute(Z, L0, l(E0), l(E)) :-
    succ(L0, L),
    blc_substitute(Z, L, E0, E).
blc_substitute(Z, L, a(E0,A0), a(E,A)) :-
    blc_substitute(Z, L, E0, E),
    blc_substitute(Z, L, A0, A).

% Local variable.
'@blc_substitute'(>, _, v(N), v(N)).
% Variable to substitute.
'@blc_substitute'(=, E0, v(N), E) :-
    blc_shift(N, 0, E0, E).
% Global variable.
'@blc_substitute'(<, _, v(N0), v(N)) :-
    succ(N, N0).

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
% blc_reduce(a(l(E0),A), E) :-
%     blc_substitute(A, 0, E0, E).
% blc_reduce(a(E0,A), a(E,A)) :-
%     blc_reduce(E0, E).
% blc_reduce(a(E,A0), a(E,A)) :-
%     blc_reduce(A0, A).
% blc_reduce(l(a(E0,v(0))), E) :-
%     false, % TODO: verify.
%     eta(0, E0, E).

'@eta'(>, v(N), v(N)).
'@eta'(<, v(N0), v(N)) :-
    succ(N, N0).

% eta(L, v(N0), v(N)) :-
%     L @< N0, !,
%     succ(N, N0).
% eta(L, v(N), v(N)) :-
%     dif(L, N).
eta(L, v(N0), v(N)) :-
    compare(O, L, N0),
    '@eta'(O, v(N0), v(N)).
eta(L0, l(E0), l(E)) :-
    succ(L0, L),
    eta(L, E0, E).
eta(L, a(E0,A0), a(E,A)) :-
    eta(L, E0, E),
    eta(L, A0, A).

% https://web.archive.org/web/20241118083658/https://www.itu.dk/%7Esestoft/papers/sestoft-lamreduce.pdf#page=5

'@blc_cbn'(A0, v(N), a(v(N),A0)).
'@blc_cbn'(A0, l(E0), E) :-
    blc_substitute(A0, 0, E0, E1),
    blc_cbn(E1, E).
'@blc_cbn'(A0, a(E1,A1), a(a(E1,A1),A0)).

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

blc_nor(v(N), v(N)).
blc_nor(l(E0), l(E1)) :-
    blc_nor(E0, E1).
blc_nor(a(E0,A0), E) :-
    blc_cbn(E0, E1),
    '@blc_nor'(A0, E1, E).


blc_type(E, T) :-
    '@blc_type'([], E, T).

'@blc_type'(Ts, v(N), T) :-
    N @>= 0,
    list_skip(N, Ts, [T|_]),
    acyclic_term(T).
'@blc_type'(Ts, l(E), (Ta->Te)) :-
    '@blc_type'([Ta|Ts], E, Te).
'@blc_type'(Ts, a(E,A), Te) :-
    '@blc_type'(Ts, A, Ta),
    '@blc_type'(Ts, E, (Ta->Te)).
