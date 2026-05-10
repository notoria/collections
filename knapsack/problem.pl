:- use_module(library(clpz)).

solution(Popularity, [Bread,Meat,Beer]) :-
    Vs = [Bread,Meat,Beer],
    Vs ins 0..sup,
    Bread + 3*Meat + 7*Beer #=< 19,
    Popularity #= 3*Bread + 10*Meat + 26*Beer,
    labeling([max(Popularity)], Vs).
