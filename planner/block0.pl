:- library("dcg").
:- library("list").


state(S0), [S0] --> [S0].
state(S0, S), [S] --> [S0].

map(G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


block(B) :-
    list_element("abc", B).

place(P) :-
    between(0, 3, P).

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

% can(S0, A) :-
%     transition(A, S0, _).
% can(S0, move(B,From,To)) :-
%     action(move(B,From,To)),
%     list_element(S0, clear(B)),
%     list_foldl(list_select, [on(B,From),clear(To)], S0, _).

% transition(move(B,From,To), S0, S) :-
%     action(move(B,From,To)),
%     list_element(S0, clear(B)),
%     list_foldl(list_select, [on(B,From),clear(To)], S0, Q),
%     list_append([on(B,To),clear(From)], Q, S).

transition(move(B,From,To)) -->
    { action(move(B,From,To)) },
    state(S0, S),
    {   list_element(S0, clear(B)),
        list_foldl(list_select, [on(B,From),clear(To)], S0, Q),
        list_append([on(B,To),clear(From)], Q, S)
    }.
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
    S0 = [clear(1),clear(3),clear(b),clear(c),on(a,0),on(b,2),on(c,a)],
    list_length(As, _),
    % list_foldl(transition, As, S0, S),
    phrase(map(transition, As), [S0], [S]),
    % list_element(S, on(a,b)),
    list_map(list_element(S), [on(a,b),on(b,c)]),
    writeq(As-S0-S), nl,
    false.
