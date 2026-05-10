:- library("fold").
:- library("is").

stern_brocot(N0/D0, Q0, Q1) :-
    foldl('@stern_brocot'(N0/D0), s(0/1,1/0), s(Q0,Q1)).

'@stern_brocot'(M/C, s(N0/D0,N1/D1), s(N2/D2,N3/D3)) :-
    N is N0+N1,
    D is D0+D1,
    S is sign(N*C-D*M),
    '@sb'(S, N/D, s(N0/D0,N1/D1), s(N2/D2,N3/D3)).

'@sb'(-1, L, s(_,H), s(L,H)).
'@sb'( 0, M, s(_,_), s(M,M)).
'@sb'( 1, H, s(L,_), s(L,H)).
