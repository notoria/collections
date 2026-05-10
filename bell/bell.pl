:- library("fold").
:- library("list").
:- library("format").
:- library("is").


% bell0(N, R) :-
%     nat(N),
%     '@bell0'(N, R).
% 
% '@bell0'(N, R) :-
%     term_compare(O, 0, N),
%     '@bell0'(O, N, R).
% 
% '@bell0'(=, 0, 1).
% '@bell0'(<, N, R) :-
%     succ(N0, N),
%     findall(Q, '@@bell0'(N0, Q), Rs),
%     list_foldl('$integer_add', Rs, 0, R).
% 
% '@@bell0'(N, R) :-
%     between(0, N, K),
%     binomial(N, K, R0),
%     '@bell0'(K, R1),
%     R is R0*R1.

bell(N, R) :-
    nat(N),
    term_compare(O, 0, N),
    '@bell'(O, N, R, [], [1|_]).

'@bell'(=, 0, R, _, [R|_]).
'@bell'(<, N, R, Rs0, Rs) :-
    succ(N0, N),
    list_foldl('@bell', Rs0, Rs, [L]),
    term_compare(O, 0, N0),
    '@bell'(O, N0, R, Rs, [L|_]).

'@bell'(R0, [R1|[R2|Rs]], [R2|Rs]) :-
    R2 is R0+R1.

binomial(N, K, R) :-
    nat(N),
    between(0, N, K),
    K0 is min(K,N-K),
    '@binomial'(N, K0, R).

'@binomial'(N, K, R) :-
    term_compare(O, 0, K),
    '@binomial'(O, N, K, R).

'@binomial'(=, _, 0, 1).
'@binomial'(<, N, K, R) :-
    succ(N0, N),
    succ(K0, K),
    '@binomial'(N0, K0, R0),
    R is R0*N/K.

factorial(N, R) :-
    nat(N),
    once(foldl('@factorial', s(N,1), s(0,R))).

'@factorial'(s(N0,F0), s(N,F)) :-
    succ(N, N0),
    '$integer_mul'(N0, F0, F).

nat(N) :-
    variable(N), !,
    foldl(succ, 0, N).
nat(N) :-
    integer(N),
    N @>= 0.
