:- use_module(library(cont)).
:- use_module(library(error)).

% What are reset/3 and shift/1?
% Paper: Schrijvers et al., 2013 -> Delimited continuations for Prolog

:- op(920, fy, *). *_.

test :-
    reset(shift(X), Ball, Cont),
    Ball = X,
    Cont = none.

next :-
    reset(oasis, Ball, Cont),
    write(Ball), nl,
    % call(Ball),
    (   Cont == none -> write('Nothing\'s next'), nl
    ;   cont(G) = Cont,
        call(G)
    ),
    (   write('Yes, this is backtracking'), nl
    ;   write('There is not way out of it'), nl
    ).

:- non_counted_backtracking(oasis/0).
oasis :-
    *false,
    shift((write('Lucky'), nl)),
    (   write('What\'s next?'), nl
    ;   write('Backtracking'), nl
    ),
    false.
oasis :-
    write('Really?'), nl.

% This doesn't seem right, it breaks at some point.
setup_call_cleanup_1(S, G, C) :-
    call(S),
    (   var(C) -> instantiation_error(setup_call_cleanup/3)
    ;   true
    ),
    catch(call(G), E1, true),
    (   catch(call(C), E2, true) ->
        (   nonvar(E1) -> throw(E1)
        ;   nonvar(E2) -> throw(E2)
        ;   true
        )
    ;   true
    ).

setup_call_cleanup(S, G, C) :-
    once(S),
    (   var(C) -> instantiation_error(setup_call_cleanup/3)
    ;   true
    ),
    (call(G) ; once(C)).
    %set_cleanup_(G, C).
    % call(G),
    % once(C).

set_cleanup_(G, C) :-
    reset(cleanup_(C), Ball, Cont),
    (   Ball = backtrack ->
        call(G),
        cont(GClean) = Cont,
        once(GClean),
        write('first?'), nl
        % write('Calling G'), nl,
        % call(G)
        % reset(GClean, _, _)
    ;   Cont = none -> call(G)
    ;   write(bad), nl
    ).

cleanup_(C) :-
    shift(backtrack),
    once(C).
cleanup_(_) :-
    shift(no_backtrack).
