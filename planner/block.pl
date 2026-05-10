:- library("dcg").
:- library("list").
:- library("reif").


state(S0), [S0] --> [S0].
state(S0, S), [S] --> [S0].

map(G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


block(B) :-
    list_element("abc", B).

place(P) :-
    list_element([0,1,2,3], P).

object(B) :-
    place(B).
object(B) :-
    block(B).

can(move(B,From,To)) --> state(S),
    {   list_foldl(list_select, [clear(B),clear(To),on(B,From)], S, _),
        block(B),
        object(To),
        dif(To, B),
        object(From),
        dif(From, To),
        dif(B, From)
    }.

action(move(B,From,To)) :-
    block(B),
    object(From),
    object(To),
    dif(B, From),
    dif(B, To),
    dif(From, To).

plan(S0, Gs, As) :-
    phrase(plan(As, S0, Gs), As).

plan([], S0, Gs) -->
    { include(Gs, S0) }.
    % { sdiff(Gs, S0, []) }. % satisfied.
plan([_|As], S0, Gs0) -->
    {   list_element(Gs0, G),
        action(A),
        achieves(A, G),
        preserves(A, Gs0),
        regress(A, Gs0, Gs)
    },
    plan(As, S0, Gs),
    [A].

achieves(move(B,From,To), G) :-
    % action(move(B,From,To)),
    list_element([on(B,To),clear(From)], G).

% preserves(A, Gs) :-
%     writeq(A), nl, '$flush_stream'(user_output),
%     S0 = [_,_,_],
%     once(transition(A, S0, _)),
%     exclude(S0, Gs).
preserves(move(B,From,To), Gs) :-
    % action(move(B,From,To)),
    % list_map(dif(on(B,From)), Gs),
    % list_map(dif(clear(To)), Gs).
    exclude([on(B,From),clear(To)], Gs).
    % sdiff([on(B,From),clear(To)], Gs, [on(B,From),clear(To)]).
    % inter([on(B,From),clear(To)], Gs, []).

% Es0 \ Es
% diff([], Es).
% diff([E0|Es0], Es) :-
%     list_map(dif(E0), Es),
%     diff(Es0, Es).

exclude(Es0, Es) :-
    list_map('@diff'(Es), Es0).

'@diff'(Es, E) :-
    list_map(dif(E), Es).

% Es0 in Es
include(Es0, Es) :-
    list_map(list_element(Es), Es0).

element([], _, false).
element([E|Es], E0, T) :-
    if_(E = E0, T = true, element(Es, E0, T)).

inter([], _, []).
inter([E0|Es0], Es1, Es) :-
    if_(element(Es1, E0), [E0|Fs] = Es, Fs = Es),
    inter(Es0, Es1, Fs).

sdiff([], _, []).
sdiff([E0|Es0], Es1, Es) :-
    if_(element(Es1, E0), Fs = Es, [E0|Fs] = Es),
    sdiff(Es0, Es1, Fs).

regress(move(B,From,To), Gs0, Gs) :-
    Relation = [on(B,To),clear(From)],
    % list_foldl(list_select, Relation, Gs0, Gs1),
    sdiff(Gs0, Relation, Gs1),
    Condition = [clear(B),on(B,From),clear(To)],
    list_foldl('@regress', Condition, Gs1, Gs).

'@regress'(A, Gs, Gs) :-
    list_element(Gs, A).
'@regress'(A, Gs0, Gs) :-
    list_map(dif(A), Gs0),
    possible(A, Gs0, Gs).

possible(on(X,Y), Gs, [on(X,Y)|Gs]) :-
    list_map(dif(clear(Y)), Gs),
    phrase(map(goal_on, Gs), Es),
    list_map(term_arg0(0), Es, Xs),
    list_map(dif(X), Xs),
    list_map(term_arg0(1), Es, Ys),
    list_map(dif(Y), Ys).
    % block(X),
    % object(Y),
    % dif(X, Y),
    % list_map(\=(on(X,_)), Gs),
    % list_map(\=(on(_,Y)), Gs).
possible(clear(X), Gs, [clear(X)|Gs]) :-
    phrase(map(goal_on, Gs), Es),
    list_map(term_arg0(1), Es, Xs),
    list_map(dif(X), Xs).
    % object(X),
    % list_map(\=(on(_,X)), Gs).

goal_on(clear(_)) --> [].
goal_on(on(X,Y)) --> [on(X,Y)].

goal_clear(clear(X)) --> [clear(X)].
goal_clear(on(_,_)) --> [].

% can(S0, A) :-
%     transition(A, S0, _).
% can(S0, move(B,From,To)) :-
%     action(move(B,From,To)),
%     list_element(S0, clear(B)),
%     list_foldl(list_select, [on(B,From),clear(To)], S0, _).

transition(move(B,From,To), S0, S) :-
    action(move(B,From,To)),
    list_element(S0, clear(B)),
    list_foldl(list_select, [on(B,From),clear(To)], S0, Q),
    list_append([on(B,To),clear(From)], Q, S).

% transition(move(B,From,To)) -->
%     { action(move(B,From,To)) },
%     state(S0, S),
%     {   list_element(S0, clear(B)),
%         list_foldl(list_select, [on(B,From),clear(To)], S0, Q),
%         list_append([on(B,To),clear(From)], Q, S)
%     }.
    % {   list_element(S0, clear(B)),
    %     list_foldl(
    %         call,
    %         [   list_foldl(list_select, [on(B,From),clear(To)]),
    %             list_append([on(B,To),clear(From)])
    %         ],
    %         S0,
    %         S
    %     )
    % }.

adds(move(B,From,To)) --> state(S0, S),
    { list_append([on(B,To),clear(From)], S0, S) }.

deletes(move(B,From,To)) --> state(S0, S),
    { list_foldl(list_select, [on(B,From),clear(To)], S0, S) }.


test :-
    false,
    S0 = [clear(1),clear(3),clear(b),clear(c),on(a,0),on(b,2),on(c,a)],
    list_length(As, _),
    % list_foldl(transition, As, S0, S),
    phrase(map(transition, As), [S0], [S]),
    % list_element(S, on(a,b)),
    list_map(list_element(S), [on(a,b),on(b,c)]),
    writeq(As-S0-S), nl,
    false.
test :-
    S0 = [clear(1),clear(3),clear(b),clear(c),on(a,0),on(b,2),on(c,a)],
    % N = 2,
    list_length(As, N),
    writeq(N), nl, '$flush_stream'(user_output),
    phrase(plan(As, S0, [on(a,b),on(b,c)]), As),
    writeq(As), nl,
    false.
