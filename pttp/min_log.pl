% Source: https://cstheory.stackexchange.com/questions/52794/which-are-the-rules-for-minimal-logic-in-both-sequent-calculus-and-natural-deduc
% Source: https://inria.hal.science/inria-00381525v1/preview/csl-Her94-lambda-bar.pdf#page=2

:- library("format").
:- library("list").
:- op( 600, yfx, ==>).
:- op( 600, xfx, <==>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400,  fy, ~).

prove(P) :-
    derive([], [P]).

derive(L0, R0) :-
    portray_clause(user_output, L0-R0),
    false.
% conjunction elimination
derive(L0, R0) :-
    list_select(P/\Q, R0, R1), !,
    derive(L0, [P|R1]),
    derive(L0, [Q|R1]).
% conjunction introduction
derive(L0, R0) :-
    list_select(P/\Q, L0, L1), !,
    derive([P,Q|L1], R0).
% disjunction elimination
derive(L0, R0) :-
    list_select(P\/Q, L0, L1), !,
    derive([P|L1], R0),
    derive([Q|L1], R0).
% disjunction introduction
derive(L0, R0) :-
    list_select(P\/Q, R0, R1), !,
    derive(L0, [P,Q|R1]).
% implication
derive(L0, R0) :-
    list_select(P==>Q, R0, R1), !,
    derive([P|L0], [Q|R1]).
derive(L0, R0) :-
    list_select(P==>Q, L0, L1), !,
    list_split(L1, L2, L3),
    derive(L2, [P]),
    derive([Q|L3], R0).
% derive(L0, R0) :-
%     list_select(P==>Q, L0, L1), !,
%     derive(L1, [P|R0]),
%     derive([Q|L1], R0).
% axiom
derive(L0, R0) :-
    list_element(L0, P),
    list_element(R0, P),
    !.
