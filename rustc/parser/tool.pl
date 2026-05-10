:- library("dcg").
:- library("list").


foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

lazy(_G__1, []) --> [].
lazy(G__1, Es) --> map(G__1, Es).

eager(G__1, [E|Es]) --> call(G__1, E), eager(G__1, Es).
eager(_G__1, []) --> [].
