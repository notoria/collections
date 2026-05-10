% Cut operation.
% Cut operation.
% Previous A, Head B, Tail C, List D, List E.
b(_, [], E, E).
b(A, [B|C], D, E) :-
    A = B,
    b(A, C, [B|D], E)
;   b(B, C, D, E).

% Count cut.
% List A, Number of cut B.
c(A, B) :-
    A = [],
    B = 0
;   A = [P|L],
    b(P, L, [], C),!,
    c(C, D),
    B is D + 1.
