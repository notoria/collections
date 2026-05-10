% Structural proof theory
:- library("format").
:- library("dcg").
:- library("fold").
:- library("list").
% :- op( 600, xfx, <=>).
:- op( 600, xfy, =>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400,  fy, ~).

% Multisets (p. 15),
% Independent contexts (p. 15 and chapter 5).

prove(F) :-
    \+ ground(F),
    throw(error(instantiation_error,prove/1)).
prove(F) :-
    foldl(succ, 0, D),
    portray_clause(user_error, depth(D)),
    prove(D, F), !.

prove(D, F) :-
    derive(D, [], F).

% split(E, S0, S) :-
%     list_split(S0, S, E).

% p. 89
% derive(D0, S0, A) :-
%     portray_clause(user_error, [D0,S0,A]),
%     false.
% logical axiom
derive(_, [A], A).
% right rules.
% introduction
derive(D, S0, A/\B) :-
    % succ(D, D0),
    list_split(S0, S1, S2),
    derive(D, S1, A),
    derive(D, S2, B).
derive(D, S0, A\/B) :-
    % succ(D, D0),
    list_element([A,B], C),
    derive(D, S0, C).
derive(D, S0, A=>B) :-
    % succ(D, D0),
    derive(D, [A|S0], B).
% left rules.
% elimination
derive(D, S0, C) :-
    % succ(D, D0),
    list_select(A/\B, S0, S1),
    derive(D, [A,B|S1], C).
derive(D, S0, C) :-
    % succ(D, D0),
    list_select(A\/B, S0, S1),
    list_split(S1, S2, S3),
    derive(D, [A|S2], C),
    derive(D, [B|S3], C).
derive(D, S0, C) :-
    % succ(D, D0),
    list_select(A=>B, S0, S1),
    list_split(S1, S2, S3),
    derive(D, S2, A),
    derive(D, [B|S3], C).
% structural rules.
% contraction for independent contexts
derive(D0, S0, C) :-
    succ(D, D0),
    ground(S0),
    list_select(A, S0, S1),
    list_map(dif(A), S1),
    derive(D, [A|S0], C).
% weakening for shared contexts
derive(D0, S0, C) :-
    succ(D, D0),
    ground(S0),
    list_select(A, S0, S1),
    ground(A),
    derive(D, S1, C).
% cut
% derive(D0, S0, C) :-
%     succ(D, D0),
%     list_split(S0, S1, S2),
%     derive(D, S1, A),
%     derive(D, [A|S2], C),
%     ground(A).
