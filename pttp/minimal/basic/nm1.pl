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

% Sets implementation.

prove(F) :-
    \+ ground(F),
    throw(error(instantiation_error,prove/1)).
prove(F) :-
    foldl(succ, 0, D),
    portray_clause(user_error, depth(D)),
    prove(D, F), !.

prove(D, F) :-
    derive(D, [], F).

% p. 36
% derive(D0, S0, A) :-
%     portray_clause(user_error, [D0,S0,A]),
%     false.
% conjunction elimination
derive(D0, S0, C) :-
    succ(D1, D0),
    list_element([C/\_,_/\C], A), derive(D1, S0, A).
    % list_element([C/\_,_/\C], A), list_element(S0, A), derive(D1, S0, A). % Cannot prove `0=>(0=>1/\2)=>2`.
    % list_element([C/\_,_/\C], A), list_element(S0, A), D1 = D1.
    % list_element([C/\_,_/\C], A), list_select(A, S0, S1), derive(D1, S1, A).
    % list_select(A/\B, S0, S1), !, derive(D1, [A,B|S1], C). % why?
    % list_select(A0/\A1, S0, S1), list_element([A0,A1], A), derive(D1, [A|S1], C). % wrong
% conjunction introduction
derive(D0, S0, A/\B) :-
    succ(D1, D0),
    derive(D1, S0, A), derive(D1, S0, B). % why? p. 32, NATURAL DEDUCTION: A Proof-Theoretical Study
    % list_split(S0, S1, S2), derive(D1, S1, A), derive(D1, S2, B).
% disjunction elimination
derive(D0, S0, C) :-
    % Cannot prove `0=>(0=>1\/1)=>1`. Why?
    succ(D1, D0),
    list_element(S0, A\/B),
    derive(D1, S0, A\/B), %
    % '$uniques'([A|S0], S4), derive(D1, S4, C),
    % '$uniques'([B|S0], S5), derive(D1, S5, C).
    %% list_append([S1,S2,S3], S0), % why?
    %% derive(D1, S1, A\/B), %
    %% '$uniques'([A|S2], S4), derive(D1, S4, C),
    %% '$uniques'([B|S3], S5), derive(D1, S5, C).
    derive(D1, [A|S0], C),
    derive(D1, [B|S0], C).
% derive(D0, S0, C) :-
%     succ(D1, D0),
%     list_select(A\/B, S0, S1),
%     list_split(S1, S2, S3),
%     derive(D1, [A|S2], C),
%     derive(D1, [B|S3], C).
% disjunction introduction
derive(D0, S0, A\/B) :-
    succ(D1, D0),
    list_element([A,B], C),
    derive(D1, S0, C).
% implication elimination
derive(D0, S0, B) :-
    succ(D1, D0),
    % list_element(S0, A=>B), % bad, why?
    %% Cannot prove `0=>(0=>0=>1)=>1`.
    %% list_split(S0, S1, S2), % why?
    %% derive(D1, S1, A=>B), %
    %% derive(D1, S2, A).
    derive(D1, S0, A=>B), %
    derive(D1, S0, A).
% derive(D0, S0, C) :-
%     succ(D1, D0),
%     list_select(A=>B, S0, S1),
%     list_split(S1, S2, S3),
%     derive(D1, S2, A),
%     derive(D1, [B|S3], C).
% implication introduction
derive(D0, S0, A=>B) :-
    succ(D1, D0),
    '$uniques'([A|S0], S1), derive(D1, S1, B).
    % derive(D1, [A|S0], B).
%% cut
%derive(D0, S0, B) :-
%    succ(D1, D0),
%    list_split(S0, S1, S2),
%    derive(D1, S1, A),
%    derive(D1, [A|S2], B).
% axiom
derive(_, S0, A) :-
    list_element(S0, A), !.
