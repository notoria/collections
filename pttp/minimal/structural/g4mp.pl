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
    derive([], F), !.

prove(_, F) :-
    derive([], F).

% p. 28
% derive(S0, A) :-
%     portray_clause(user_error, [S0,A]),
%     false.
% logical axiom
derive(S0, A) :-
    atomic(A),
    list_element(S0, A).
% right rules.
% introduction
derive(S0, A/\B) :-
    derive(S0, A),
    derive(S0, B).
derive(S0, A\/B) :-
    list_element([A,B], C),
    derive(S0, C).
derive(S0, A=>B) :-
    derive([A|S0], B).
% left rules.
% elimination
derive(S0, C) :-
    list_select(A/\B, S0, S1),
    % !,
    derive([A,B|S1], C).
derive(S0, C) :-
    list_select(A\/B, S0, S1),
    % !,
    derive([A|S1], C),
    derive([B|S1], C).
% p. 122
derive(S0, E) :-
    list_select(P=>B, S0, S1),
    atomic(P),
    list_element(S1, P),
    % !,
    derive([B|S1], E).
derive(S0, E) :-
    list_select(C/\D=>B, S0, S1),
    % !,
    derive([C=>(D=>B)|S1], E).
derive(S0, E) :-
    list_select(C\/D=>B, S0, S1),
    % !,
    derive([C=>B,D=>B|S1], E).
derive(S0, E) :-
    list_select((C=>D)=>B, S0, S1),
    % !,
    derive([C,D=>B|S1], D),
    derive([B|S1], E).
