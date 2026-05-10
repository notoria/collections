transform(new_subgoal, S0, S) :-
    list_select(A-Rho, S0, S).
transform(positive_return, S0, S) :-
    list_select(A-Rho, S0, S).
