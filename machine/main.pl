run_machine0(Inputs) :-
    start_state(StartState),
    machine0(Inputs, StartState).

machine0([], State) :- final_state(State).
machine0([Input|Inputs], State) :-
    transition_function(Input, State, NextState),
    machine0(Inputs, NextState).


:- use_module(library(lists), [foldl/4]).

run_machine(Inputs) :-
    start_state(StartState),
    foldl(transition_relation, Inputs, StartState, FinalState),
    final_state(FinalState).
