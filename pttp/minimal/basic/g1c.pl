% Basic proof theory
:- library("format").
:- library("dcg").
:- library("fold").
:- library("list").
:- op( 600, xfy, =>).
:- op( 600, xfx, <=>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400,  fy, ~).

% Multisets implementation, classical logic.

prove(F) :-
    \+ ground(F),
    throw(error(instantiation_error,prove/1)).
prove(F) :-
    foldl(succ, 0, D),
    portray_clause(user_error, depth(D)),
    prove(D, F), !.

prove(D, F) :-
    derive(D, [], [F]).

% p. 61, p. 62
% implication
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A=>B, L0, L1),
    derive(D1, L1, [A|R0]),
    derive(D1, [B|L1], R0).
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A=>B, R0, R1),
    derive(D1, [A|L0], [B|R1]).
% conjunction
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A/\B, L0, L1),
    derive(D1, [A,B|L1], R0).
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A/\B, R0, R1),
    derive(D1, L0, [A|R1]),
    derive(D1, L0, [B|R1]).
% disjunction
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A\/B, L0, L1),
    derive(D1, [A|L1], R0),
    derive(D1, [B|L1], R0).
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A\/B, R0, R1),
    derive(D1, L0, [A,B|R1]).
% contraction
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_element(L0, A),
    derive(D1, [A|L0], R0).
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_element(R0, A),
    derive(D1, L0, [A|R0]).
% weakening
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A, L0, L1),
    derive(D1, L1, R0).
derive(D0, L0, R0) :-
    succ(D1, D0),
    list_select(A, R0, R1),
    derive(D1, L0, R1).
% axiom
derive(_, L0, R0) :-
    list_element(L0, A), list_element(R0, A), !.
