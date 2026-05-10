list_skip(N, Es0, Es) :-
    '@list_skip'(0, N, Es0, Es).

'@list_skip'(N0, N, Es0, Es) :-
    N0 == N, !,
    Es0 = Es.
'@list_skip'(N, N, Es, Es).
'@list_skip'(N0, N, [_|Es1], Es) :-
    succ(N0, N1),
    '@list_skip'(N1, N, Es1, Es).

list_element(Es, E) :- member(E, Es).

list_foldl(_G_3, [], S, S).
list_foldl(G_3, [E|Es], S0, S) :-
    call(G_3, E, S0, S1),
    list_foldl(G_3, Es, S1, S).

list_map(G_1, Es) :- maplist(G_1, Es).

list_map(G_1, Es0, Es) :- maplist(G_1, Es0, Es).
