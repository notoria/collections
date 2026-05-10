:- library("format").
:- library("dcg").
:- library("fold").
:- library("list").
:- op( 600, xfy, =>).
:- op( 600, xfx, <=>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400,  fy, ~).

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    list_map(=(A), Cs),
    bindings(Bs).

type(N, T) :-
    phrase(type(T, N, 0), Vs0),
    bindings(Vs0),
    '$unique_variables'(Vs0, Vs),
    list_append(Vs, _, "pqrstuvwxyz").
    % [0|_] = Vs,
    % list_chain(succ, Vs).

type(V, S, S) --> [V].
type(E, S0, S) -->
    { succ(S1, S0), list_element([A/\B,A\/B,A=>B], E) },
    type(A, S1, S2),
    type(B, S2, S).

generate :-
    foldl(succ, 0, S),
    call_nth(type(S, T), _Nth),
    portray_clause(user_output, T),
    % S-_Nth @>= 4-11827, !.
    S @> 4, !.

check :-
    '$stream_read'(stream(0), _, _, _, E),
    % portray_clause(user_output, E),
    check(E),
    % prove(E), portray_clause(user_output, E),
    check.

check(E) :-
    % portray_clause(user_error, E),
    once(prove(4, E)),
    portray_clause(user_output, E).
check(_).

provable(D) :-
    integer(D),
    foldl(succ, 0, S),
    call_nth(type(S, T), Nth),
    % portray_clause(user_error, S-Nth),
    succ(E, D), \+ prove(E, T),
    once(prove(D, T)),
    portray_clause(user_output, [S,Nth,T]),
    false.

unprovable(D) :-
    integer(D),
    foldl(succ, 0, S),
    call_nth(type(S, T), Nth),
    % portray_clause(user_error, S-Nth),
    succ(D, E), once(prove(E, T)),
    \+ prove(D, T),
    portray_clause(user_output, [S,Nth,T]),
    false.
