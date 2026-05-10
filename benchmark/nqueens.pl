:- library("list").
:- flag(occurs_check, false).

% N-Queens benchmark (uses length/2)
%
% Many Prolog systems provide length/2 as a built-in or in a standard library.
% This version is useful for performance comparisons because it avoids spending
% most runtime in a Prolog-level list length implementation on large N.
%
% Usage:
%   ?- queens_solutions(8, Count).
%   Count = 92.

select_(X, [X|Xs], Xs).
select_(X, [Y|Ys], [Y|Zs]) :-
  select_(X, Ys, Zs).

% A pruned generator: builds a permutation incrementally while checking safety
% so we avoid exploring the full N! search space.
queens(N, Qs) :-
  list_length(Cols, N), list_chain(succ, [0|Cols]),
  queens_(Cols, [], Qs).

queens_([], Qs, Qs).
queens_(Cols, Placed, Qs) :-
  select_(Q, Cols, Tail),
  safe_(Q, Placed, 1),
  queens_(Tail, [Q|Placed], Qs).

safe_(_, [], _).
safe_(Q, [Q1|Qs], D) :-
  Q \== Q1, % Q =\= Q1,
  '$integer_add'(E0, Q1, Q), '$integer_abs'(E0, E), D \== E, % abs(Q - Q1) =\= D,
  '$integer_add'(1, D, D1), % D1 is D + 1,
  safe_(Q, Qs, D1).

queens_solutions(N, Count) :-
  countall(queens(N, _), Count).

test :-
    countall(queens(12, _), _).
