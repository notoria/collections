'@sml'(_Xss, S0, S, _, Xs0, Xs) :-
    variable(Xs0), !,
    Xs = Xs0,
    S = S0.
'@sml'(Xss, S0, S, _, Xs0, Xs) :-
    '$list_element'(Xss, Ys), Ys == Xs0, !,
    Xs = Xs0,
    S = S0.
'@sml'(_Xss, S0, S, M, Xs0, Xs) :-
    S0 == M, !,
    Xs = Xs0,
    S = S0.
'@sml'(Xss, S0, S, M, [X|Xs0], Xs) :- !,
    succ(S0, S1),
    '@sml'([[X|Xs0]|Xss], S1, S, M, Xs0, Xs).
'@sml'(_Xss, S, S, _, Xs, Xs).

sml(S, M, Xs0, Xs) :-
    '@sml'([], 0, S, M, Xs0, Xs).
