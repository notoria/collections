%:- module(permutation, [arrangement/2, arrangementr/2, permutation/2]).
%:- use_module(library(lists), [member/2, same_length/2, select/3]).

permutation(Es0, Es) :-
    same_length(Es0, Es),
    foldl(select, Es, Es0, []).

%permutation(As0, As) :-
%    same_length(As0, As),
%    permutation_(As0, As).
%
%permutation_([], []).
%permutation_(As0, [A|As]) :-
%    select(A, As0, As1),
%    permutation_(As1, As).

arrangement(Es0, Es) :-
    foldl(select, Es, Es0, _).

%arrangement([], []).
%arrangement([A|As], [B|Bs]) :-
%    arrangement_([A|As], [B|Bs]).
%
%arrangement_(_, []).
%arrangement_(As0, [A|As]) :-
%    select(A, As0, As1),
%    arrangement_(As1, As).

repetition(Es0, Es) :-
    all(element(Es0), Es).

%arrangementr([], []).
%arrangementr([A|As], Bs) :-
%    arrangementr_([A|As], Bs).
%
%arrangementr_(_, []).
%arrangementr_(As0, [A|As]) :-
%    member(A, As0),
%    arrangementr_(As0, As).
