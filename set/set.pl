:- library("list").


% S = S0 \ T
diff(T, S0, S) :-
    list_append(T, S0, S1),
    '$uniques'(S1, S2), % S2 = T union S0
    list_append(T, S, S2). % S = S2 \ T

% S = T inter S0
inter(T, S0, S) :-
    list_append(S0, T, S1),
    '$singles'(S1, S2), % S2 = T symdiff S0
    diff(S2, S1, S). % S = (S0 union T) \ (T symdiff S0)

% S = T union S0
union(T, S0, S) :-
    list_append(S0, T, S1),
    '$uniques'(S1, S).
