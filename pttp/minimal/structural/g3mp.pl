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
% Shared contexts (p. 15 and chapter 2).

prove(F) :-
    \+ ground(F),
    throw(error(instantiation_error,prove/1)).
prove(F) :-
    foldl(succ, 0, D),
    portray_clause(user_error, depth(D)),
    prove(D, F), !.

prove(D, F) :-
    derive(D, [], F).

derive_axiom(S0, A) :-
    list_element(S0, A), atomic(A), !.

% p. 28
% derive(D0, S0, A) :-
%     portray_clause(user_error, [D0,S0,A]),
%     false.
% logical axiom
derive(_, S0, A) :-
    % derive_axiom(S0, A).
    list_element(S0, A), atomic(A), !.
% right rules.
% introduction
derive(D, S0, A/\B) :-
    derive(D, S0, A),
    derive(D, S0, B).
derive(D, S0, A\/B) :-
    list_element([A,B], C),
    derive(D, S0, C).
derive(D, S0, A=>B) :-
    derive(D, [A|S0], B).
% left rules.
% elimination
derive(D, S0, C) :-
    list_select(A/\B, S0, S1),
    derive(D, [A,B|S1], C).
derive(D, S0, C) :-
    list_select(A\/B, S0, S1),
    derive(D, [A|S1], C),
    derive(D, [B|S1], C).
derive(D0, S0, C) :-
    succ(D, D0),
    list_select(A=>B, S0, S1),
    derive(D, S0, A),
    derive(D0, [B|S1], C).
