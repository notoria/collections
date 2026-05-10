:- library("dcg").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

dcg_map(G__1, []) --> [].
dcg_map(G__1, [E|Es]) -->
    call(G__1, E), dcg_map(G__1, Es).

dcg_map(G__2, []) --> [].
dcg_map(G__2, [E0|Es0], [E|Es]) -->
    call(G__2, E0, E), dcg_map(G__2, Es0, Es).

dcg_foldl(G__3, [], S, S) --> [].
dcg_foldl(G__3, [E|Es], S0, S) -->
    call(G__3, E, S0, S1), dcg_foldl(G__3, Es, S1, S).

identity(X) --> [X].
