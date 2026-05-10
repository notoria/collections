% https://en.wikipedia.org/wiki/Sequent_calculus
% Gentzen style
% Source: https://cstheory.stackexchange.com/questions/52794/which-are-the-rules-for-minimal-logic-in-both-sequent-calculus-and-natural-deduc
% Source: https://inria.hal.science/inria-00381525v1/preview/csl-Her94-lambda-bar.pdf#page=2

:- library("format").
:- library("dcg").
:- library("fold").
:- library("list").
:- op( 600, xfy, =>).
:- op( 600, xfx, <=>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400,  fy, ~).

prove(P) :-
    derive([], [P]).

% derive(D, S0, A) :-
%     portray_clause(user_output, D-S0-A),
%     false.
% conjunction elimination
% derive(L0, R0) :-
%     list_select(P/\Q, R0, R1), !,
%     derive(L0, [P|R1]),
%     derive(L0, [Q|R1]).
% % conjunction introduction
% derive(L0, R0) :-
%     list_select(P/\Q, L0, L1), !,
%     derive([P,Q|L1], R0).
% % disjunction elimination
% derive(L0, R0) :-
%     list_select(P\/Q, L0, L1), !,
%     derive([P|L1], R0),
%     derive([Q|L1], R0).
% % disjunction introduction
% derive(L0, R0) :-
%     list_select(P\/Q, R0, R1), !,
%     derive(L0, [P,Q|R1]).
% % implication
% derive(L0, R0) :-
%     list_select(P=>Q, R0, R1), !,
%     derive([P|L0], [Q|R1]).
% derive(L0, R0) :-
%     list_select(P=>Q, L0, L1), !,
%     list_split(L1, L2, L3),
%     derive(L2, [P]),
%     derive([Q|L3], R0).
% cut
% derive(D0, S0, B) :-
%     succ(D1, D0),
%     list_split(S0, S1, S2),
%     derive(D1, S1, A),
%     derive(D1, [A|S2], B).
% p. 32
% implication
derive(L0, R0) :-
    list_select(A=>B, L0, L1), !,
    derive(L1, [A|R0]),
    derive([B|L1], R0).
derive(L0, R0) :-
    list_select(A=>B, R0, R1), !,
    derive([A|L0], [B|R1]).
% axiom
derive(L0, R0) :-
    list_element(L0, A),
    list_element(R0, A), !.
