:- library("list").
:- library("format").
:- include("../bagof/bagof").
:- include("wall_time").
:- include("inferences").

permutation(Es0, Es) :-
    list_equisized(Es0, Es),
    list_foldl(list_select, Es, Es0, []).

bench(N) :-
    between(0, N, Ln),
    list_length(Ls, Ln),
    wall_time(inferences(countall(setof(t, permutation(Ls, Ls), _), Cnt))),
    portray_clause(user_output, result(Ln,Cnt)),
    false.

% ?- list_length(L, _), wall_time(inferences(countall(setof(t, permutation(L, L), _), N))).
