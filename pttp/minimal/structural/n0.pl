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

% Multisets implementation.

prove(F) :-
    \+ ground(F),
    throw(error(instantiation_error,prove/1)).
prove(F) :-
    foldl(succ, 0, D),
    portray_clause(user_error, depth(D)),
    prove(D, F), !.

prove(D, F) :-
    derive(D, [], F).

split(E, S0, S) :-
    list_split(S0, S, E).

% p. 167
derive(D0, S0, A) :-
    portray_clause(user_error, [D0,S0,A]),
    false.
derive(_, [A], A).
% introduction
derive(D0, S0, A/\B) :-
    succ(D, D0),
    list_foldl(split, [S1,S2], S0, []),
    derive(D, S1, A),
    derive(D, S2, B).
derive(D0, S0, A\/B) :-
    succ(D, D0),
    list_element([A,B], C),
    list_split(S0, _, S1),
    derive(D, S1, C).
derive(D0, S0, A=>B) :-
    succ(D, D0),
    derive(D, [A|S0], B).
% elimination
derive(D0, S0, C) :-
    succ(D, D0),
    % list_element(S0, A/\B), %
    list_foldl(split, [S1,S2], S0, []),
    derive(D, S1, A/\B),
    derive(D, [A,B|S2], C),
    ground(A/\B).
derive(D0, S0, C) :-
    succ(D, D0),
    % list_element(S0, A\/B), %
    list_foldl(split, [S1,S2,S3], S0, []),
    derive(D, S1, A\/B),
    derive(D, [A|S2], C),
    derive(D, [B|S3], C),
    ground(A\/B).
derive(D0, S0, C) :-
    succ(D, D0),
    % list_element(S0, A=>B), %
    list_foldl(split, [S1,S2,S3], S0, []),
    derive(D, S1, A=>B),
    derive(D, S2, A),
    derive(D, [B|S3], C),
    ground(A=>B).
