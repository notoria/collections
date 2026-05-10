:- library("format").
:- library("dcg").
:- library("list").


print(E) -->
    print(0, E).

print(L, v(N)) -->
    [A],
    { succ(L0, L), '$integer_add'(I, N, L0), '$integer_add'(0'a, I, C), '$char_code'(A, C) }.
print(L0, l(E)) -->
    { succ(L0, L) },
    "\x03bb\", % "
    [A],
    { '$integer_add'(0'a, L0, C), '$char_code'(A, C) },
    " ",
    paren1(L, E).
print(L, a(E0,E1)) -->
    "(", paren0(L, E0), " ", paren1(L, E1), ")".

paren0(L, v(N)) --> print(L, v(N)).
paren0(L, l(E)) --> print(L, l(E)).
paren0(L, a(E0,E1)) --> paren0(L, E0), " ", paren1(L, E1).

paren1(L, v(N)) --> print(L, v(N)).
paren1(L, l(E)) --> print(L, l(E)).
paren1(L, a(E0,E1)) --> "(", paren0(L, E0), " ", paren1(L, E1), ")".


subst(Z, L, v(N), E) :-
    '$term_compare'(R, L, N, _, _),
    '@subst'(R, Z, v(N), E).
subst(Z, L0, l(E0), l(E)) :-
    '$integer_add'(1, L0, L),
    subst(Z, L, E0, E).
subst(Z, L, a(E0,A0), a(E,A)) :-
    subst(Z, L, E0, E),
    subst(Z, L, A0, A).

% Global variable.
'@subst'(<, _, v(N0), v(N)) :-
    '$integer_add'(1, N, N0).
% Variable to substitute.
'@subst'(=, E0, v(N), E) :-
    shift(N, 0, E0, E).
% Local variable.
'@subst'(>, _, v(N), v(N)).

% Global variable of the argument.
shift(M, L, v(N0), v(N)) :-
    L @=< N0, !,
    '$integer_add'(M, N0, N).
% Local variable of the argument.
shift(_, _, v(N), v(N)).
shift(M, L, a(E0,A0), a(E,A)) :-
    shift(M, L, E0, E),
    shift(M, L, A0, A).
shift(M, L0, l(E0), l(E)) :-
    succ(L0, L),
    shift(M, L, E0, E).

% reduce(v(N), v(N)).
reduce(l(E0), l(E)) :-
    reduce(E0, E).
reduce(a(E0,A), a(E,A)) :-
    reduce(E0, E).
reduce(a(l(E0),A), E) :-
    subst(A, 0, E0, E).
reduce(a(E,A0), a(E,A)) :-
    reduce(A0, A).
reduce(l(a(E0,v(0))), E) :-
    false,
    eta(0, E0, E).

eta(L, v(N0), v(N)) :-
    L @< N0, !,
    succ(N, N0).
eta(L, v(N), v(N)) :-
    dif(L, N).
eta(L0, l(E0), l(E)) :-
    succ(L0, L),
    eta(L, E0, E).
eta(L, a(E0,A0), a(E,A)) :-
    eta(L, E0, E),
    eta(L, A0, A).

blc_sized(S, E) :-
    nat(S),
    phrase('@blc_sized'(E, -1, S, 0), G_0s),
    list_map(call, G_0s).

'@blc_sized'(v(N), L, S, S) --> { L @>= 0 }, [between(0, L, N)].
'@blc_sized'(l(E), L0, S0, S) -->
    { '$integer_add'(1, S1, S0), S1 @>= 0, '$integer_add'(1, L0, L) },
    '@blc_sized'(E, L, S1, S).
'@blc_sized'(a(E,A), L, S0, S) -->
    { '$integer_add'(1, S1, S0), S1 @>= 0 },
    '@blc_sized'(E, L, S1, S2),
    '@blc_sized'(A, L, S2, S).

nat(N) :-
    '$variable'(N), !,
    '@nat'(0, N).
nat(N) :-
    '$integer'(N),
    N @>= 0.

'@nat'(N, N).
'@nat'(N0, N) :-
    '$integer_add'(N0, 1, N1),
    '@nat'(N1, N).

'$list_skip'(S, M, Es, Es0) :-
    '$skip_max_list'(S, M, Es, Es0).

type(E, T) :-
    '@type'([], E, T).

'@type'(Ts, v(N), T) :-
    N @>= 0,
    '$list_skip'(N, N, Ts, [T|_]),
    acyclic(T).
'@type'(Ts, l(E), (Ta->Te)) :-
    '@type'([Ta|Ts], E, Te).
'@type'(Ts, a(E,A), Te) :-
    '@type'(Ts, A, Ta),
    '@type'(Ts, E, (Ta->Te)).

gen :-
    between(0, 7, S),
    % list_length(_, S),
    % S = 8,
    % S @>= 8,
    Se = user_error,
    portray_clause(user_error, S),
    blc_sized(S, E0),
    % S @> 5,
    type(E0, _),
    reduce(E0, _),
    list_chain(reduce, [E0|Es]),
    list_last(Es, E), \+ reduce(E, _),
    phrase(print(E0), Cs0),
    phrase(print(E), Cs),
    So = user_output,
    list_map(list_map(put_char(So)), [Cs0,"-",Cs]), nl,
    '$stream_flush'(So),
    false.
