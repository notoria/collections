:- library("reif").

identity(E) --> [E].

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

line(Cs0, [C|Cs1], Cs) :-
    '@line'(Cs0, [C|Cs1], Cs).

'@line'(Cs0, [], []) :-
    Cs0 = [].
'@line'(Cs0, [C|Cs1], Cs) :-
    if_(C='\n', '@line0'(Cs0, [C|Cs1], Cs), '@line1'(Cs0, [C|Cs1], Cs)).

'@line0'([], [_|Cs], Cs).

'@line1'([C|Cs0], [C|Cs1], Cs) :-
    '@line'(Cs0, Cs1, Cs).

split(C, Cs0, [C1|Cs1], Cs) :-
    '@split'(C, Cs0, [C1|Cs1], Cs).

'@split'(_, [], [], []).
'@split'(C, Cs0, [C1|Cs1], Cs) :-
    if_(C=C1,
        '@split_then'(C, Cs0, [C1|Cs1], Cs),
        '@split_else'(C, Cs0, [C1|Cs1], Cs)
    ).

'@split_then'(C, [], [C|Cs], Cs).

'@split_else'(C, [C0|Cs0], [C0|Cs1], Cs) :-
    '@split'(C, Cs0, Cs1, Cs).
