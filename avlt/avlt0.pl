% Source: https://www.cs.cmu.edu/~15122/slides/review/16-avlt.pdf
% AVL Tree.

avlt_empty(t).

avlt_height(t, 0).
avlt_height(t(_,_,L,R), H) :-
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$term_compare'(_, Hl, Hr, _, H0),
    '$integer_add'(1, H0, H).

avlt_insert(K, V, t, t(K,V,t,t)).
avlt_insert(K, V, t(K0,V0,L0,R0), T) :-
    % '$arg'(unify, 0, T0, K0),
    term_compare(Rel, K, K0),
    avlt_insert(Rel, K, V, t(K0,V0,L0,R0), T).

avlt_insert(>, K, V, t(K0,V0,L,R0), T) :-
    avlt_insert(K, V, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_right(D, t(K0,V0,L,R), T).
avlt_insert(=, K, V, t(K,_,L,R), t(K,V,L,R)).
avlt_insert(<, K, V, t(K0,V0,L0,R), T) :-
    avlt_insert(K, V, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_left(D, t(K0,V0,L,R), T).

avlt_remove(K, V, t(K0,V0,L0,R0), T) :-
    term_compare(Rel, K, K0),
    avlt_remove(Rel, K, V, t(K0,V0,L0,R0), T).

avlt_remove(>, K, V, t(K0,V0,L,R0), T) :-
    avlt_remove(K, V, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_left(D, t(K0,V0,L,R), T).
avlt_remove(=, K, V, t(K,V,L,R), T) :-
    once(avlt_remove_(L, R, T)).
avlt_remove(<, K, V, t(K0,V0,L0,R), T) :-
    avlt_remove(K, V, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_right(D, t(K0,V0,L,R), T).

avlt_remove_(t, R, R).
avlt_remove_(L, t, L).
avlt_remove_(L, R, T) :-
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$term_compare'(Rel, Hl, Hr, _, _),
    avlt_remove_(Rel, L, R, T).

avlt_remove_(<, L, R0, T) :-
    avlt_remove_minimum(K0, V0, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_left(D, t(K0,V0,L,R), T).
avlt_remove_(=, L, R0, T) :- % Arbitrary choice right.
    avlt_remove_minimum(K0, V0, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_left(D, t(K0,V0,L,R), T).
% avlt_remove_(=, L0, R, T) :- % Arbitrary choice left.
%     avlt_remove_maximum(K0, V0, L0, L),
%     avlt_height(L, Hl),
%     avlt_height(R, Hr),
%     '$integer_add'(D, Hl, Hr),
%     avlt_balance_right(D, t(K0,V0,L,R), T).
avlt_remove_(>, L0, R, T) :-
    avlt_remove_maximum(K0, V0, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_right(D, t(K0,V0,L,R), T).


avlt_remove_minimum(K, V, T0, T) :-
    avlt_remove_minimum_(K, V, T0, T), !.

avlt_remove_minimum_(K, V, t(K,V,t,R), R).
avlt_remove_minimum_(K, V, t(K0,V0,L0,R), T) :-
    avlt_remove_minimum_(K, V, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_right(D, t(K0,V0,L,R), T).


avlt_remove_maximum(K, V, T0, T) :-
    avlt_remove_maximum_(K, V, T0, T), !.

avlt_remove_maximum_(K, V, t(K,V,L,t), L).
avlt_remove_maximum_(K, V, t(K0,V0,L,R0), T) :-
    avlt_remove_maximum_(K, V, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$integer_add'(D, Hl, Hr),
    avlt_balance_left(D, t(K0,V0,L,R), T).


avlt_balance_left(-2, t(K0,V0,t(K1,V1,L1,R1),R0), T) :-
    avlt_height(L1, Hl),
    avlt_height(R1, Hr),
    Hl @> Hr, !,
    avlt_rotate_right(t(K0,V0,t(K1,V1,L1,R1),R0), T).
avlt_balance_left(-2, t(K,V,L0,R), T) :- !,
    avlt_rotate_left(L0, L),
    avlt_rotate_right(t(K,V,L,R), T).
avlt_balance_left(D, T, T) :-
    D @> -2.

avlt_balance_right(2, t(K0,V0,L0,t(K1,V1,L1,R1)), T) :-
    avlt_height(L1, Hl),
    avlt_height(R1, Hr),
    Hl @< Hr, !,
    avlt_rotate_left(t(K0,V0,L0,t(K1,V1,L1,R1)), T).
avlt_balance_right(2, t(K,V,L,R0), T) :- !,
    avlt_rotate_right(R0, R),
    avlt_rotate_left(t(K,V,L,R), T).
avlt_balance_right(D, T, T) :-
    D @< 2.

avlt_rotate_left(t(K0,V0,L0,t(K1,V1,L1,R1)), t(K1,V1,t(K0,V0,L0,L1),R1)).
avlt_rotate_right(t(K0,V0,t(K1,V1,L1,R1),R0), t(K1,V1,L1,t(K0,V0,R1,R0))).
