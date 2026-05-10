% Source: https://www.cs.cmu.edu/~15122/slides/review/16-avl.pdf
% AVL Tree.

avlt(T) :-
    variable(T),
    throw(error(instantiation_error,avlt/1)).
avlt(t).
avlt(t(K,_,H,L,R)) :-
    ground(K),
    '$nonvariable'(H),
    integer(H),
    avlt(L),
    avlt(R),
    avlt_compare_(L, <, K),
    avlt_compare_(R, >, K),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H).

avlt_compare_(t, _, _).
avlt_compare_(t(K0,_,_,_,_), >, K) :-
    K0 @> K.
avlt_compare_(t(K0,_,_,_,_), <, K) :-
    K0 @< K.


avlt_empty(t).


avlt_height(t, 0).
avlt_height(t(_,_,H,_,_), H).


avlt_left(t(_,_,_,L,_), L).
avlt_right(t(_,_,_,_,R), R).


avlt_minimum(T, K, V) :-
    foldl(avlt_left, T, t(K,V,_,t,_)), !.

avlt_maximum(T, K, V) :-
    foldl(avlt_right, T, t(K,V,_,_,t)), !.

%/*
avlt_walk(pre).
avlt_walk(in).
avlt_walk(post).
avlt_walk(level).

avlt_taker(key, K, _, K).
avlt_taker(value, _, V, V).
avlt_taker(entry, K, V, K-V).

avlt_keys(pre, T, Es) :-
    avlt_pre_walker(avlt_taker(key), T, Es, []).
avlt_keys(in, T, Es) :-
    avlt_in_walker(avlt_taker(key), T, Es, []).
avlt_keys(post, T, Es) :-
    avlt_post_walker(avlt_taker(key), T, Es, []).
avlt_keys(level, T, Es) :-
    avlt_level_walker(avlt_taker(key), [T|Ts], Ts, Es, []), !.

avlt_values(pre, T, Es) :-
    avlt_pre_walker(avlt_taker(value), T, Es, []).
avlt_values(in, T, Es) :-
    avlt_in_walker(avlt_taker(value), T, Es, []).
avlt_values(post, T, Es) :-
    avlt_post_walker(avlt_taker(value), T, Es, []).
avlt_values(level, T, Es) :-
    avlt_level_walker(avlt_taker(value), [T|Ts], Ts, Es, []), !.

avlt_entries(pre, T, Es) :-
    avlt_pre_walker(avlt_taker(entry), T, Es, []).
avlt_entries(in, T, Es) :-
    avlt_in_walker(avlt_taker(entry), T, Es, []).
avlt_entries(post, T, Es) :-
    avlt_post_walker(avlt_taker(entry), T, Es, []).
avlt_entries(level, T, Es) :-
    avlt_level_walker(avlt_taker(entry), [T|Ts], Ts, Es, []), !.

avlt_pre_walker(Taker, t, Es, Es).
avlt_pre_walker(Taker, t(K,V,_,L,R), [E|Es0], Es) :-
    call(Taker, K, V, E),
    avlt_pre_walker(Taker, L, Es0, Es1),
    avlt_pre_walker(Taker, R, Es1, Es).

avlt_in_walker(Taker, t, Es, Es).
avlt_in_walker(Taker, t(K,V,_,L,R), Es0, Es) :-
    call(Taker, K, V, E),
    avlt_in_walker(Taker, L, Es0, [E|Es1]),
    avlt_in_walker(Taker, R, Es1, Es).

avlt_post_walker(Taker, t, Es, Es).
avlt_post_walker(Taker, t(K,V,_,L,R), Es0, Es) :-
    call(Taker, K, V, E),
    avlt_post_walker(Taker, L, Es0, Es1),
    avlt_post_walker(Taker, R, Es1, [E|Es]).

avlt_level_walker(Taker, [], _, Es, Es).
avlt_level_walker(Taker, [T|Ts0], Ts, Es0, Es) :-
    avlt_level_walker(Taker, T, Ts0, Ts, Es0, Es).

% avlt_level_walker(Taker, [], _, Es, Es) :- !.
% avlt_level_walker(Taker, [t|Ts0], Ts, Es0, Es) :-
%     !, % Slow but stack efficient.
%     avlt_level_walker(Taker, Ts0, Ts, Es0, Es).
% avlt_level_walker(Taker, [t(K,V,_,L,R)|Ts0], [L,R|Ts], [E|Es0], Es) :-
%     call(Taker, K, V, E),
%     avlt_level_walker(Taker, Ts0, Ts, Es0, Es).

avlt_level_walker(Taker, t, Ts0, Ts, Es0, Es) :-
    avlt_level_walker(Taker, Ts0, Ts, Es0, Es).
avlt_level_walker(Taker, t(K,V,_,L,R), Ts0, [L,R|Ts], [E|Es0], Es) :-
    call(Taker, K, V, E),
    avlt_level_walker(Taker, Ts0, Ts, Es0, Es).
%*/


avlt_search(t(K0,V0,H0,L0,R0), K, V) :-
    compare(Rel, K, K0),
    avlt_search(Rel, t(K0,V0,H0,L0,R0), K, V).

avlt_search(>, t(_,_,_,_,R), K, V) :-
    avlt_search(R, K, V).
avlt_search(=, t(K,V,_,_,_), K, V).
avlt_search(<, t(_,_,_,L,_), K, V) :-
    avlt_search(L, K, V).


/*
avlt_all(G_2, T) :-
    avlt_relate(G_2, T).

% Pre-order
avlt_any(G_2, t(K,V,_,_,_)) :-
    call(G_2, K, V).
avlt_any(G_2, t(_,_,_,L,_)) :-
    avlt_any(G_2, L).
avlt_any(G_2, t(_,_,_,_,R)) :-
    avlt_any(G_2, R).

avlt_map(G_2, T0, T) :-
    avlt_relate(G_2, T0, T).

avlt_relate(G_2, t).
avlt_relate(G_2, t(K,V,_,L,R)) :-
    call(G_2, K, V),
    avlt_relate(G_2, L),
    avlt_relate(G_2, R).

avlt_relate(G_2, t, t).
avlt_relate(G_2, t(K,V0,H,L0,R0), t(K,V,H,L,R)) :-
    call(G_2, V0, V),
    avlt_relate(G_2, L0, L),
    avlt_relate(G_2, R0, R).

avlt_relate(G_2, t, t, t).
avlt_relate(G_2, t(K,V0,H,L0,R0), t(K,V1,H,L1,R1), t(K,V,H,L,R)) :-
    call(G_2, V0, V1, V),
    avlt_relate(G_2, L0, L1, L),
    avlt_relate(G_2, R0, R1, R).
%*/


avlt_insert(K, V, t, t(K,V,1,t,t)).
avlt_insert(K, V, t(K0,V0,H0,L0,R0), T) :-
    % '$arg'(unify, 0, T0, K0),
    compare(Rel, K, K0),
    avlt_insert(Rel, K, V, t(K0,V0,H0,L0,R0), T).

avlt_insert(>, K, V, t(K0,V0,_,L,R0), T) :-
    avlt_insert(K, V, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_right(D, t(K0,V0,H,L,R), T).
avlt_insert(=, K, V, t(K,_,H,L,R), t(K,V,H,L,R)).
avlt_insert(<, K, V, t(K0,V0,_,L0,R), T) :-
    avlt_insert(K, V, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_left(D, t(K0,V0,H,L,R), T).


avlt_remove(K, V, t(K0,V0,H0,L0,R0), T) :-
    % '$arg'(unify, 0, T0, K0),
    compare(Rel, K, K0),
    avlt_remove(Rel, K, V, t(K0,V0,H0,L0,R0), T).

avlt_remove(>, K, V, t(K0,V0,_,L,R0), T) :-
    avlt_remove(K, V, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_left(D, t(K0,V0,H,L,R), T).
avlt_remove(=, K, V, t(K,V,_,L,R), T) :-
    once(avlt_remove_(L, R, T)).
avlt_remove(<, K, V, t(K0,V0,_,L0,R), T) :-
    avlt_remove(K, V, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_right(D, t(K0,V0,H,L,R), T).

avlt_remove_(t, R, R).
avlt_remove_(L, t, L).
avlt_remove_(L, R, T) :-
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$lcmp'(Rel, Hl, Hr, _, _),
    avlt_remove_(Rel, L, R, T).

avlt_remove_(<, L, R0, T) :-
    avlt_remove_minimum(K0, V0, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_left(D, t(K0,V0,H,L,R), T).
avlt_remove_(=, L, R0, T) :- % Arbitrary choice right.
    avlt_remove_minimum(K0, V0, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_left(D, t(K0,V0,H,L,R), T).
% avlt_remove_(=, L0, R, T) :- % Arbitrary choice left.
%     avlt_remove_maximum(K0, V0, L0, L),
%     avlt_height(L, Hl),
%     avlt_height(R, Hr),
%     '$number_sub'(Hr, Hl, D),
%     '$lcmp'(_, Hl, Hr, _, H0),
%     '$number_add'(1, H0, H),
%     avlt_balance_right(D, t(K0,V0,H,L,R), T).
avlt_remove_(>, L0, R, T) :-
    avlt_remove_maximum(K0, V0, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_right(D, t(K0,V0,H,L,R), T).


avlt_remove_minimum(K, V, T0, T) :-
    avlt_remove_minimum_(K, V, T0, T), !.

avlt_remove_minimum_(K, V, t(K,V,_,t,R), R).
avlt_remove_minimum_(K, V, t(K0,V0,_,L0,R), T) :-
    avlt_remove_minimum_(K, V, L0, L),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_right(D, t(K0,V0,H,L,R), T).


avlt_remove_maximum(K, V, T0, T) :-
    avlt_remove_maximum_(K, V, T0, T), !.

avlt_remove_maximum_(K, V, t(K,V,_,L,t), L).
avlt_remove_maximum_(K, V, t(K0,V0,_,L,R0), T) :-
    avlt_remove_maximum_(K, V, R0, R),
    avlt_height(L, Hl),
    avlt_height(R, Hr),
    '$number_sub'(Hr, Hl, D),
    '$lcmp'(_, Hl, Hr, _, H0),
    '$number_add'(1, H0, H),
    avlt_balance_left(D, t(K0,V0,H,L,R), T).


avlt_balance_left(-2, t(K0,V0,H0,t(K1,V1,H1,L1,R1),R0), T) :-
    avlt_height(L1, Hl),
    avlt_height(R1, Hr),
    Hl @> Hr, !,
    avlt_rotate_right(t(K0,V0,H0,t(K1,V1,H1,L1,R1),R0), T).
avlt_balance_left(-2, t(K,V,_,L0,R), T) :- !,
    avlt_rotate_left(L0, L),
    avlt_rotate_right(t(K,V,_,L,R), T).
avlt_balance_left(D, T, T) :-
    D @> -2.

avlt_balance_right(2, t(K0,V0,H0,L0,t(K1,V1,H1,L1,R1)), T) :-
    avlt_height(L1, Hl),
    avlt_height(R1, Hr),
    Hl @< Hr, !,
    avlt_rotate_left(t(K0,V0,H0,L0,t(K1,V1,H1,L1,R1)), T).
avlt_balance_right(2, t(K,V,_,L,R0), T) :- !,
    avlt_rotate_right(R0, R),
    avlt_rotate_left(t(K,V,_,L,R), T).
avlt_balance_right(D, T, T) :-
    D @< 2.

avlt_rotate_left(
    t(K0,V0,_,L0,t(K1,V1,_,L1,R1)), t(K1,V1,H0,t(K0,V0,H1,L0,L1),R1)
) :-
    avlt_height(L0, Hl1),
    avlt_height(L1, Hr1),
    '$lcmp'(_, Hl1, Hr1, _, I0),
    '$number_add'(1, I0, H1),
    avlt_height(R1, Hr0),
    '$lcmp'(_, H1, Hr0, _, I1),
    '$number_add'(1, I1, H0).
avlt_rotate_right(
    t(K0,V0,_,t(K1,V1,_,L1,R1),R0), t(K1,V1,H0,L1,t(K0,V0,H1,R1,R0))
) :-
    avlt_height(R0, Hl1),
    avlt_height(R1, Hr1),
    '$lcmp'(_, Hl1, Hr1, _, I0),
    '$number_add'(1, I0, H1),
    avlt_height(L1, Hl0),
    '$lcmp'(_, Hl0, H1, _, I1),
    '$number_add'(1, I1, H0).
