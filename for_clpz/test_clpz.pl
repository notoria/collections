:- use_module(library(lists)).
:- use_module('clpz.pl').

permutation(Es0, Es) :-
    same_length(Es0, Es),
    foldl(select, Es, Es0, []).

% Testing: Z == 0
test(1, [B, E, X], Cls) :-
    Clauses = [B #= 0, X #= 0, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 1.
test(2, [B, E, X], Cls) :-
    Clauses = [B #> 1, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 1 plus instantiation.
test(3, [B, E, X], Cls) :-
    Clauses = [B #> 1, B #= 2, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 0, B < 8, E >= 0, E < 4.
test(4, [B, E, X], Cls) :-
    Clauses = [B #> 0, B #< 8, E #>= 0, E #< 4, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 2, B < 8, E >= 2, E < 4.
test(5, [B, E, X], Cls) :-
    Clauses = [B #> 2, B #< 8, E #>= 2, E #< 4, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 0, E >= 3.
test(10, [B, E, X], Cls) :-
    Clauses = [B #> 0, E #>= 3, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 0, E >= 3 plus instantiation(E).
test(11, [B, E, X], Cls) :-
    Clauses = [B #> 0, E #>= 3, E #= 4, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 0, E >= 3 plus instantiation(B).
test(12, [B, E, X], Cls) :-
    Clauses = [B #> 0, E #>= 3, B #= 2, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% Testing: B > 0, E >= 3 plus instantiation(B, E).
test(13, [B, E, X], Cls) :-
    Clauses = [B #> 0, E #>= 3, B #= 2, E #= 4, B ^ E #= X],
    permutation(Clauses, Cls),
    maplist(call, Cls).
% New feature.
test(100, [B, E, X], Cls) :-
    Clauses = [X #< B ^ (E + 1), B ^ E #=< X, X #= 10, B #> 1],
    permutation(Clauses, Cls),
    maplist(call, Cls).
test(101, [B, E, X], Cls) :-
    Clauses = [X #< B ^ (E + 1), B ^ E #=< X, X #=< 10, B #> 1],
    permutation(Clauses, Cls),
    maplist(call, Cls).
