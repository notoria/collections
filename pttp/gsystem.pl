% Source: https://github.com/simonbaese/WangsLlgorithm
% Source: https://coursys.sfu.ca/2018sp-cmpt-384-d1/pages/Wang
% Source: https://www.cs.bham.ac.uk/research/projects/poplog/doc/popteach/wang
% Source: https://www.uobabylon.edu.iq/eprints/publication_11_16133_34.pdf
% Source: https://cse.buffalo.edu/~rapaport/563S05/wang.html
% Source: https://www21.in.tum.de/teaching/sar/SS20/2.pdf
% Source: https://logicafhuc.files.wordpress.com/2014/09/dagostino-m-gabbay-d-et-al-eds-handbook-of-tableau-methods-1998.pdf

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
% negation
derive(L0, R0) :-
    list_select(~P, L0, L1), !,
    derive(L1, [P|R0]).
derive(L0, R0) :-
    list_select(~P, R0, R1), !,
    derive([P|L0], R1).
% implication
derive(L0, R0) :-
    list_select(P==>Q, L0, L1), !,
    derive(L1, [P|R0]),
    derive([Q|L1], R0).
derive(L0, R0) :-
    list_select(P==>Q, R0, R1), !,
    derive([P|L0], [Q|R1]).
% End.
derive(L0, R0) :-
    list_element(L0, P),
    list_element(R0, P),
    !.
