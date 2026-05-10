:- use_module(library(clpz)).
:- use_module(library(lists)).

dot(Us, Vs, D) :-
    same_length(Us, Vs),
    dot_(Us, Vs, 0, D).

dot_([], [], D, D).
dot_([U|Us], [V|Vs], D0, D) :-
    D1 #= U * V + D0,
    dot_(Us, Vs, D1, D).

min([M0|Ms], M) :-
    min_(Ms, M0, M).
min_([], Min, Min).
min_([M|Ms], Min0, Min) :-
    Min1 #= min(Min0, M),
    min_(Ms, Min1, Min).

solve(Amounts) :-
    Total = 1505,
    Prices = [215, 275, 335, 355, 420, 580],

    length(Prices, N),
    length(Amounts, N),
    min(Prices, Min),
    D #= Total // Min - 1,
    Amounts ins 0..D,
    % sum(Amounts*Prices) #= Total,
    dot(Amounts, Prices, Total),

    labeling([], Amounts).

