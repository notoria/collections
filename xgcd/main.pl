:- library("list").
:- library("fold").

xgcd(A, B, R, U, V) :-
    list_element([A,B], T),
    '$variable'(T), !,
    throw(error(instantiation_error,xgcd/5)).
xgcd(A, B, R, U, V) :-
    list_element([A,B,R,U,V], T),
    '$nonvariable'(T),
    \+ integer(T), !,
    throw(error(type_error(integer,T),xgcd/5)).
xgcd(A, B, R, U, V) :-
    foldl('$xgcd', s(A,B,1,0,0,1), s(R,0,U,V,_,_)), !.
    % '$xgcd'(A, B, R, 1, 0, 0, 1, U, V), !.

%'$xgcd'(R, 0, R, U, V, _, _, U, V).
%'$xgcd'(A0, B0, R, U0, V0, U1, V1, U, V) :-
%    B0 \= 0,
%    '$integer_ddqr'(floor, A0, B0, Q0, R0),
%    foldl(call, ['$integer_mul'(Q0),'$number_sub'(U0)], U1, U2),
%    foldl(call, ['$integer_mul'(Q0),'$number_sub'(V0)], V1, V2),
%    '$xgcd'(B0, R0, R, U1, V1, U2, V2, U, V).

'$xgcd'(s(A,B,U0,V0,U1,V1), s(B,R,U1,V1,U2,V2)) :-
    B \= 0,
    '$integer_ddqr'(floor, A, B, Q, R),
    % U2 #= U0 - Q * U1.
    foldl(call, ['$integer_mul'(Q),'$number_sub'(U0)], U1, U2),
    % V2 #= V0 - Q * V1.
    foldl(call, ['$integer_mul'(Q),'$number_sub'(V0)], V1, V2).
