% Source: https://github.com/simonbaese/WangsAlgorithm
% Source: https://coursys.sfu.ca/2018sp-cmpt-384-d1/pages/Wang
% Source: https://www.cs.bham.ac.uk/research/projects/poplog/doc/popteach/wang
% Source: https://www.uobabylon.edu.iq/eprints/publication_11_16133_34.pdf
% Source: https://cse.buffalo.edu/~rapaport/563S05/wang.html
% Source: https://www21.in.tum.de/teaching/sar/SS20/2.pdf
% Source: https://logicafhuc.files.wordpress.com/2014/09/dagostino-m-gabbay-d-et-al-eds-handbook-of-tableau-methods-1998.pdf

:- library("list").
:- op( 600, yfx, =>).
:- op( 600, xfx, <=>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400,  fy, ~).

prove(F) :-
    derive([], [F]).

prove(_, F) :-
    derive([], [F]).

% derive(L, R) :-
%     writeq([L,R]), nl,
%     false.
% Direct.
derive(L, R) :-
    list_select(P/\Q, L, L0), !,
    derive([P,Q|L0], R).
derive(L, R) :-
    list_select(P\/Q, R, R0), !,
    derive(L, [P,Q|R0]).
% Branch.
derive(L, R) :-
    list_select(P/\Q, R, R0), !,
    derive(L, [P|R0]),
    derive(L, [Q|R0]).
derive(L, R) :-
    list_select(P\/Q, L, L0), !,
    derive([P|L0], R),
    derive([Q|L0], R).
% Negation.
derive(L, R) :-
    list_select(~P, L, L0), !,
    derive(L0, [P|R]).
derive(L, R) :-
    list_select(~P, R, R0), !,
    derive([P|L], R0).
% Extension.
derive(L, R) :-
    list_select(P=>Q, L, L0), !,
    derive([~P\/Q|L0], R).
derive(L, R) :-
    list_select(P=>Q, R, R0), !,
    derive(L, [~P\/Q|R0]).
derive(L, R) :-
    list_select(P<=>Q, L, L0), !,
    derive([(~P\/Q)/\(P\/ ~Q)|L0], R).
derive(L, R) :-
    list_select(P<=>Q, R, R0), !,
    derive(L, [(~P\/Q)/\(P\/ ~Q)|R0]).
% End.
derive(L, R) :-
    list_element(L, P),
    list_element(R, P),
    !.
