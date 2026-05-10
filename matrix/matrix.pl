:- use_module(library(clpz)).
:- use_module(library(format)).
:- use_module(library(lists)).

matrix2 :-
    Vs = [A,B,C,D],
    M = [[A,B],[C,D]],
    #A* #D- #C* #B #= 1,
    #Lp #= 9, #Ln #= - #Lp,
    Vs ins Ln..Lp,
    labeling([], Vs),
    maplist(portray_clause, M), nl,
    false.

matrix3 :-
    Vs = [A,B,C,D,E,F,G,H,I],
    M = [[A,B,C],[D,E,F],[G,H,I]],
    % A*(E*I-F*H)-B*(D*I-F*G)+C*(D*H-E*G) #= 1,
    #A* #E* #I- #A* #F* #H- #B* #D* #I+ #B* #F* #G+ #C* #D* #H- #C* #E* #G #= 1,
    #Lp #= 9, #Ln #= - #Lp,
    maplist(all_distinct, M),
    transpose(M, T),
    maplist(all_distinct, T),
    % Vs ins Ln..Lp, % Good.
    % Vs ins 0..Lp, % A bit easier.
    Vs ins 1..Lp, % Enough.
    labeling([], Vs),
    maplist(portray_clause, M), nl,
    false.
