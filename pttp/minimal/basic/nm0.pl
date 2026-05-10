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

% Multisets implementation.

prove(F) :-
    \+ ground(F),
    throw(error(instantiation_error,prove/1)).
prove(F) :-
    foldl(succ, 0, D),
    portray_clause(user_error, depth(D)),
    derive(D, [], F), !.

derive(0, S0, F) :-
    portray_clause(user_error, S0-F),
    false.
% p.36
% conjunction introduction
derive(D0, S0, A/\B) :-
    succ(D1, D0),
    derive(D1, S0, A),
    derive(D1, S0, B).
% conjunction elimination
derive(_D0, S0, A0) :-
    % succ(D1, _D0),
    % list_element([A0/\_,_/\A0], A), list_select(A, S0, S1), derive(D1, S1, A).
    list_element([A0/\_,_/\A0], A), list_element(S0, A).
% disjunction introduction
derive(D0, S0, A\/B) :-
    succ(D1, D0),
    list_element([A,B], C),
    derive(D1, S0, C).
% disjunction elimination
derive(D0, S0, C) :-
    succ(D1, D0),
    list_select(A\/B, S0, S1),
    derive(D1, S1, A\/B),
    derive(D1, [A|S1], C),
    derive(D1, [B|S1], C).
% implication introduction
derive(D0, S0, A=>B) :-
    succ(D1, D0),
    derive(D1, [A|S0], B).
% implication elimination
derive(D0, S0, B) :-
    succ(D1, D0),
    list_select(A, S0, S1),
    derive(D1, S1, A=>B),
    derive(D1, S1, A).
% axiom
derive(_, S0, A) :-
    list_element(S0, A).
