:- library("dcg").
:- library("list").
:- library("format").

map(_, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

[], [[]] --> [].
[E|Es], [[E|Es]] --> [].
k --> [A,_], map(call, A).
cake, [C,[B|A]] --> [A,B], { list_append(A, [B], C) }.

loop :-
    % Is = [[],[k],[cake,cake,cake,k],cake,cake,k].
    Dup = [[],cake,cake,k,cake,k],
    I = [[[]],cake,k,k],
    list_append(Dup, I, Is0),
    list_append([Is0], Is0, Is),
    portray_clause(user_output, Is),
    phrase(map(call, Is), S0, S),
    portray_clause(user_output, S0-S).
