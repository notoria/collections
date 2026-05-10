%:- use_module(library(clpz)).
:- use_module(library(cont)).

inc :-
    get(S),
    S1 is S + 1,
    % S1 #= S + 1,
    put(S1).

get(S) :- shift(g(S)).
put(S) :- shift(p(S)).

run_state_(Goal, Sin, Sout) :-
    reset(Goal, Ball, Cont),
    (   Ball = g(S) ->
        S = Sin,
        cont(G) = Cont,
        run_state_(G, Sin, Sout)
    ;   Ball = p(S) ->
        (   Cont == none -> S = Sout
        ;   cont(G) = Cont,
            run_state_(G, S, Sout)
        )
    ).

run_state(Goal, Sin, Sout) :-
    reset(Goal, Ball, Cont),
    (   Cont == none -> Sin = Sout
    ;   Ball = g(S) ->
        S = Sin,
        cont(G) = Cont,
        run_state(G, Sin, Sout)
    ;   Ball = p(S) ->
        cont(G) = Cont,
        run_state(G, S, Sout)
    ).

c(E) :- shift(c(E)).

phrase(Goal, Lin, Lout) :-
    reset(Goal, Term, Cont),
    (   Cont == none -> Lin = Lout
    ;   Term = c(E) ->
        Lin = [E|Lmid],
        cont(G) = Cont,
        phrase(G, Lmid, Lout)
    ).
