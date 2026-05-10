:- library("list").

% Number of variables, max number of literal per clause, conjunction of clauses
generate(Vn, Ln, Cs) :-
    succ(Vn0, Vn),
    list_foldl('@clause'(Vn0,Ln), Cs, s(0,[]), _).

'@clause'(Vn0, Ln, Ls, s(N0,Ess), s(N,[Es|Ess])) :-
    between(N0, Ln, N),
    list_length(Ls, N),
    list_map('@@literal', Ls, Es),
    list_foldl('@@clause'(Vn0), Es, [], _),
    list_map(@>(Es), Ess),
    list_map(term_arg0(0), Ls, Vs),
    '$uniques'(Vs, Vs).

'@@literal'(-(A), l(A,0)).
'@@literal'(+(A), l(A,1)).

'@@clause'(Vn0, E, Es, [E|Es]) :-
    term_arg0(0, E, A),
    between(0, Vn0, A),
    list_map(@>(E), Es).

% :- library("format").
% 
% test :-
%     list_equisized(Cs, _),
%     generate(3, 4, Cs),
%     portray_clause(user_output, Cs),
%     false.
