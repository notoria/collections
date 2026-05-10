:- library("list").
:- library("reif").

binary_rle([B|Bs], [B|Es]) :-
    binary(B),
    list_foldl('@brle', Bs, s(B,1,Es), s(_,N,[N])).

'@brle'(B, s(B0,N0,Es0), s(B,N,Es)) :-
    binary(B),
    % if_(B0 = B, (succ(N0, N), Es0 = Es), (N = 1, Es0 = [N0|Es])).
    if_(B0 = B, '@brle_then'(N0, N, Es0, Es), '@brle_else'(N0, N, Es0, Es)).

binary(0).
binary(1).

'@brle_then'(N0, N, Es, Es) :-
    succ(N0, N).

'@brle_else'(N0, 1, [N0|Es], Es).
