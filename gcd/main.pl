:- library("list").

gcd(A, B, R) :-
    list_foldl('@gcd', _, s(A,B), s(R,0)), !.

'@gcd'(_, s(A0,B0), s(B,R)) :-
    '$term_compare'(_, A0, B0, B, A),
    '$integer_add'(R, B, A).
% '@gcd'(_, s(A,B), s(B,R)) :-
%     '$integer_ddqr'(floor, A, B, _, R).

xgcd(A, B, R, U, V) :-
    list_foldl('@xgcd', _, s(A,B,1,0,0,1), s(R,0,U,V,_,_)), !.

'@xgcd'(_, s(A,B,U0,V0,U1,V1), s(B,R,U1,V1,U,V)) :-
    '$integer_ddqr'(floor, A, B, Q, R),
    % U #= U0 - Q * U1.
    '$integer_mul'(Q, U1, U2), '$integer_add'(U, U2, U0),
    % V #= V0 - Q * V1.
    '$integer_mul'(Q, V1, V2), '$integer_add'(V, V2, V0).
