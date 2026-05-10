% From https://biblio.ugent.be/publication/4132263/file/4132264.pdf

:- use_module(library(cont)).

inc :-
    get(S),
    S1 is S + 1,
    put(S1).

get(S) :- shift(get(S)).
put(S) :- shift(put(S)).

run_state(Goal, Sin, Sout) :-
    % reset(Goal, Cont, Command),
    reset(Goal, Command, Cont), % Second arg is like a description of step.
    % write('goal: '), write(Goal), nl,
    % write('cont: '), write(Cont), nl,
    % write('command: '), write(Command), nl, nl,
    % (   Cont == 0 -> Sout = Sin
    (   Command = get(S) ->
        S = Sin,
        cont(G) = Cont,
        run_state(G, Sin, Sout)
    ;   Command = put(S) ->
        Sout = S
        % cont(G) = Cont,
        % run_state(G, S, Sout)
    ).

test_state :-
    run_state(inc, 0, S),
    write('S: '), write(S), nl.

c(E) :- shift(c(E)).

phrase(Goal, Lin, Lout) :-
    % reset(Goal, Cont, Term),
    reset(Goal, Term, Cont),
    % (   Cont == 0 -> Lin = Lout
    (   Cont == none -> Lin = Lout
    ;   Term = c(E) ->
        Lin = [E|Lmid],
        cont(G) = Cont,
        phrase(G, Lmid, Lout)
        % phrase(Cont, Lmid, Lout)
    ).
