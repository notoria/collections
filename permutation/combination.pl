:- library("list").

combination(Es0, Es) :-
    list_split(Es0, Es, _).

%combination([], []).
%combination([L|Ls], [L|Ms]) :-
%    combination(Ls, Ms).
%combination([_|Ls], Ms) :-
%    combination(Ls, Ms).

combinationr(Es0, Es) :-
    list_foldl('@choice', Es, Es0, _).

'@choice'(E, [E|Es], [E|Es]).
'@choice'(E, [_|Es0], Es) :-
    '@choice'(E, Es0, Es).

%combinationr([], []).
%combinationr([L|Ls], Ms) :-
%    combinationr_(Ms, [L|Ls]).
%
%combinationr_([], _).
%combinationr_([M|Ms], [M|Ls]) :-
%    combinationr_(Ms, [M|Ls]).
%combinationr_([M|Ms], [_|Ls]) :-
%    combinationr_([M|Ms], Ls).

% combinationr0(_, []).
% combinationr0([M|Ls], [M|Ms]) :-
%     combinationr0([M|Ls], Ms).
% combinationr0([_|Ls], [M|Ms]) :-
%     combinationr0(Ls, [M|Ms]).
