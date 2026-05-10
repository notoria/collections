% Source: https://en.wikipedia.org/wiki/Sequent_calculus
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

prove(L, P, D) :-
    between(0, L, D0),
    % foldl(succ, 0, D0),
    derive(D0, [], P), !,
    D = D0.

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
% derive(S0, P\/Q) :-
%     derive(S0, P),
%     derive(S0, Q).
% % disjunction introduction
% derive(S0, R) :-
%     list_select(P\/Q, S0, S1),
%     derive([P,Q|S1], R).
%     % list_split(S1, S2, S3),
%     % derive(P, R),
%     % derive(Q, R).
% p. 29
% cut
% derive(D0, S0, B) :-
%     succ(D1, D0),
%     list_split(S0, S1, S2),
%     derive(D1, S1, A),
%     derive(D1, [A|S2], B).
% implication introduction
derive(D0, S0, A=>B) :-
    succ(D1, D0),
    derive(D1, [A|S0], B).
% implication elimination
derive(D0, S0, C) :-
    succ(D1, D0),
    list_select(A=>B, S0, S1),
    list_split(S1, S2, S3),
    derive(D1, S2, A),
    derive(D1, [B|S3], C).
% axiom
derive(_, S0, A) :-
    list_element(S0, A), !.
