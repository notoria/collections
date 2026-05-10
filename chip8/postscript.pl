:- library("dcg").


number(N) --> { number_chars(N, Cs) }, map(identity, Cs).

execute(translate(X,Y)) --> number(X), " ", number(Y), " ", "translate".

execute(scale(X,Y)) --> number(X), " ", number(Y), " ", "scale".
