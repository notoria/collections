:- use_module(library(debug)).
:- use_module(library('$toplevel')).
:- use_module(library(atts), [call_residue_vars/2]).
:- use_module(library(charsio), [read_term_from_chars/2]).
:- use_module(library(format), [format/2]).


:- use_module(library(dif)).
/*

p([_, _, _]).
p([_, A, B]) :- dif(A, B).

test_p :-
    Query = "p(Xs).",
    % read_term_from_chars(Query, G, [variable_names(Eqs0), variables(AllInitVs)]),
    read_term_from_chars(Query, G),
    term_variables(G, AllInitVs),
    AllInitVs = [V],
    Eqs0 = ['Xs' = V],
    output(G, Eqs0, AllInitVs, Os),
    (   Os = "Xs=[_A,_B,_C]."
    ;   Os = "Xs=[_A,_B,_C], dif:dif(_B,_C)."
    ).

:- use_module(library(freeze)).

a :- freeze(_, false).

test_a :-
    Query = "a.",
    % read_term_from_chars(Query, G, [variable_names(Eqs0), variables(AllInitVs)]),
    read_term_from_chars(Query, G),
    term_variables(G, AllInitVs),
    Eqs0 = [],
    output(G, Eqs0, AllInitVs, Os),
    Os = "freeze:freeze(_A, user:false).".
% */

:- use_module(library(lambda)).

test_lambda :-
    Query = "Cs+\\ (Cs=[A,B,_,_], dif(A,B)).",
    ExpectedOutput = "Cs=[_A,_B,_C,_D], dif:dif(_A,_B)",
    % read_term_from_chars(Query, G, [variable_names(Eqs0), variables(AllInitVs)]),
    read_term_from_chars(Query, G),
    term_variables(G, AllInitVs),
    AllInitVs = [Cs, A, B|_],
    Eqs0 = ['Cs'=Cs, 'A'=A, 'B'=B],
    term_variables(Eqs0, InterestVs),
    '$toplevel':list_filter(not(in(InterestVs)), AllInitVs, AnonVs),
    call_residue_vars(G, ResVs),
    term_variables(G, NewVs),
    '$toplevel':terms_equations(Eqs0, AllInitVs, InterestVs, AnonVs, ResVs, NewVs, Terms, AllEqs),
    '$toplevel':print_goal(Terms, AllEqs, 0, Output),
    (   ExpectedOutput \== Output ->
        true,
        format("Query: \"~s\"\n", [Query]),
        format("Error: \"~s\" \\== \"~s\" \n", [ExpectedOutput, Output])
    ;   true
    ).

test_query(Query, ExpectedOutputs) :-
    read_term_from_chars(Query, G, [variable_names(Eqs0), variables(AllInitVs)]),
    term_variables(Eqs0, InterestVs),
    '$toplevel':list_filter(not(in(InterestVs)), AllInitVs, AnonVs),
    call_residue_vars(G, ResVs),
    term_variables(G, NewVs),
    '$toplevel':terms_equations(Eqs0, AllInitVs, InterestVs, AnonVs, ResVs, NewVs, Terms, AllEqs),
    '$toplevel':print_goal(Terms, AllEqs, 0, Output),
    (   \+ '$toplevel':eq_member(Output, ExpectedOutputs) ->
        true,
        format("Query: \"~s\"\n", [Query]),
        format("Unexpected output: \"~s\"\n", [Output])
    ;   true
    ).

tests :-
    Query = "Cs+\\ (Cs=[A,B,_,_], dif(A,B)).",
    ExpectedOutputs = ["Cs=[_A,_B,_C,_D], dif:dif(_A,_B)"],
    test_query(Query, ExpectedOutputs).
