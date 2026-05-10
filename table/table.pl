:- use_module(library(iso_ext)).

:- dynamic(m0/1).
:- dynamic(m0/3).
:- dynamic(s0/1).

% Stateful.
% m(Goal0) :-
%     copy_term(Goal0, Goal),
%     call(Goal),
%     assertz(m(Goal)),
%     Goal0 = Goal.

m0(G0) :-
    s0(G0).
m0(G0) :-
    functor(G0, A, N),
    (   m0(A, N, L) ->
        true
    ;   L = 0,
        assertz(m0(A, N, L))
    ),
    functor(G, A, N),
    call_nth(G, M),
    M > L,
    assertz(s0(G)),
    succ(M0, M),
    retract(m0(A, N, M0)),
    assertz(m0(A, N, M)),
    G0 = G.

:- use_module(library(error)).

succ(X, S) :-
    can_be(integer,X),
    can_be(integer,S),
    ( nonvar(X) -> S is X+1 ; X is S-1, X >= 0 ).

:- use_module(library(lists)).

choice(A) :-
    member(A, "the quick brown fox jumps over the lazy dog.").
