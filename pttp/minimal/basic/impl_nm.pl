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
    derive(D, [], F), !.

% p. 29
% derive(_, S0, A) :-
%     portray_clause(user_error, S0-A),
%     false.
% implication
derive(D0, S0, C) :-
    succ(D1, D0),
    list_select(A=>B, S0, S1),
    list_split(S1, S2, S3),
    derive(D1, S2, A),
    derive(D1, [B|S3], C).
derive(D0, S0, A=>B) :-
    succ(D1, D0),
    derive(D1, [A|S0], B).
% cut
derive(D0, S0, B) :-
    succ(D1, D0),
    list_split(S0, S1, S2),
    derive(D1, S1, A),
    derive(D1, [A|S2], B).
% axiom
derive(_, S0, A) :-
    list_element(S0, A), !.
