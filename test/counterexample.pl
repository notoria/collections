:- include("tools/bindings").
:- library("list").
:- library("fold").
:- library("log").

:- flag(occurs_check, false).

% template(_=','(_,_)).
template(_='.'(_,_)).
% template(_='.'(_,_,_)).

search :-
    foldl(succ, 0, Gn),
    % between(0, 4, Gn),
    search(Gn).

search(Gn) :-
    list_length(Gs, Gn),
    portray_clause(user_output, Gn),
    Gs0 = [_=a,_=b,_=c],
    list_map(template, Gs),
    '$unique_variables'(Gs, Vs0),
    '$unique_variables'(Gs0+Gs, Vs1),
    call_nth(bindings(Vs1), N),
    log(user_error, 17, N, N),
    list_map(call, Gs0),
    '$unique_variables'(Vs0, Vs), list_split(Vs, _, [A,B,C]),
    copy(A+B+C+Gs, T),
    list_map(call, Gs),
    ground(A+B+C),
    A \= B, A \= C, B \= C,
    % portray_clause(user_error, T),
    countall(
        (list_foldl(list_select, [X,Y,Z], [A,B,C], []), test(X, Y, Z)),
        Count
    ),
    Count @>= 1,
    portray_clause(user_output, N-T),
    halt.

select(E, S0, S) :-
    list_select(E, S0, S),
    ground(E).

% test(A, B, C) :-
%     acyclic(B),
%     A @< B,
%     B @< C,
%     mercio(>, A, C).
% test(A, B, C) :-
%     acyclic(B),
%     A @< B,
%     B @< C,
%     A @> C.
% test(A, B, C) :-
%     mercio(<, A, B),
%     mercio(<, B, C),
%     % mercio(>, A, C).
%     % acyclic(A+B+C), \+ (A @< B, B @< C).
test(A, B, C) :-
    naish_compare(<, A, B),
    naish_compare(<, B, C),
    % \+ naish_compare(<, A, C).
    % naish_compare(>, A, C).
    acyclic(B), \+ (A @< B, B @< C).
% test(A, B, C) :-
%     cmp(<, A, B),
%     cmp(<, B, C),
%     \+ cmp(<, A, C).
%     % cmp(>, A, C).
%     % \+ (A @< B, B @< C).
%     % \+ (mercio(<, A, B), mercio(<, B, C)).
% test(A, B, C) :-
%     A @< B,
%     B @< C,
%     A @> C.
%     \+ (cmp(<, A, B), cmp(<, B, C)).

cmp(R, U, V) :-
    cmp(R, [], [U], [V]).

cmp(=, Ts, [], []).
cmp(R, Ts, [U|Us], [V|Vs]) :-
    U == V, !,
    cmp(R, Ts, Us, Vs).
cmp(R, Ts, [U|_], [V|_]) :-
    list_element([U,V], W),
    variable(W),
    !,
    throw(error(instantiation_error,cmp/3)).
cmp(R, Ts, [U|_], [V|_]) :-
    term_functor(U, N0/A0),
    term_functor(V, N1/A1),
    term_compare(R, A0/N0, A1/N1), R \= (=), !,
    R = R0.
cmp(R, Ts, [U|_], [V|_]) :-
    \+ list_map(\==(U-V), Ts), !,
    % mercio(R, U, V). % Bad.
    false.
cmp(R, Ts, [U|Us0], [V|Vs0]) :-
    term_functor(U, F),
    term_functor(V, F),
    U =.. [N|Us1],
    V =.. [N|Vs1],
    list_append(Us1, Us0, Us),
    list_append(Vs1, Vs0, Vs),
    cmp(R, [U-V,V-U|Ts], Us, Vs).

% https://math.stackexchange.com/questions/210711/natural-order-of-rational-trees
truncate(_, T, U) :-
    variable(T), !,
    U = T.
truncate(0, T, U) :- !,
    term_functor(T, N/A),
    U = A/N.
truncate(S0, T, U) :-
    succ(S, S0),
    T =.. [N|Ts],
    list_map(truncate(S), Ts, Us),
    U =.. [N|Us].

% ?- L = [L], A = [[a|L]|c], B = [[b]|b], C = [[c|L]|a], A @< B, B @< C, mercio(>, A, C).
% mercio(O, X, Y) :-
%     acyclic(X), !,
%     term_compare(O, X, Y).
% mercio(O, X, Y) :-
%     acyclic(Y), !,
%     term_compare(O, X, Y).
mercio(O, X, Y) :-
    X == Y, !,
    O = (=).
mercio(O, X, Y) :-
    foldl('$integer_add'(1), 0, N),
    truncate(N, X, A),
    truncate(N, Y, B),
    term_compare(O0, A, B),
    O0 \= (=), !,
    O = O0.

naish(X, Y) :-
    naish([], X, Y).

naish(S, X, Y) :-
    compound(X),
    list_element(S, Z-Y), X == Z, !.
naish(S, X, Y) :-
    compound(X), !,
    list_length(S, N),
    X =.. [F|L],
    list_map(naish([X-'$IDX'(N)|S]), L, R),
    Y =.. [F|R].
naish(_, X, X).

/* Lee Naish */
naish_compare(C, X, Y) :-
    naish(X, A),
    naish(Y, B),
    term_compare(C, A, B).
