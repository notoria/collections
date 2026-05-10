% Source: https://stackoverflow.com/a/34532109
% Source: https://stackoverflow.com/a/1506337

:- library("dcg").
:- library("list").
:- library("format").

permutation(Es0, Es) :-
    list_equisized(Es0, Es),
    list_foldl(list_select, Es, Es0, []).

unrank(R, Es0, Es) :-
    list_equisized(Es0, Es),
    list_length(Es0, N0),
    factorial(N0, F0),
    succ(F, F0),
    between(0, F, R),
    list_equisized(Es0, Qs),
    list_foldl('@unranker', Qs, s(N0,R), s(0,0)),
    once(phrase(foldl(nselect, Qs, Es0, []), Es)).

rank(R, Es0, Es) :-
    list_equisized(Es0, Es),
    list_equisized(Es0, Qs0),
    phrase(foldl(nselect, Qs0, Es0, []), Es),
    list_reversed(Qs0, Qs),
    list_foldl('@ranker', Qs, s(0,0), s(N0,R)).

'@unranker'(Q, s(N0,R0), s(N,R)) :-
    '$integer_add'(1, N, N0),
    factorial(N, F),
    '$integer_ddqr'(floor, R0, F, Q, R).

'@ranker'(Q, s(N0,R0), s(N,R)) :-
    '$integer_add'(1, N0, N),
    factorial(N0, F),
    % list_foldl(call, ['$integer_mul'(F),'$integer_add'(R0)], Q, R).
    '$integer_mul'(F, Q, P),
    '$integer_add'(P, R0, R).

factorial(N, F) :-
    '$integer'(N),
    list_foldl('@factorial', _, s(0,1), s(N,F0)), !,
    F = F0.

'@factorial'(_, s(N0,F0), s(N,F)) :-
    '$integer_add'(1, N0, N),
    '$integer_mul'(N, F0, F).

nselect(N, E, Es0, Es) :-
    list_foldl('@nselect', _, s(0,Es0,Es), s(N,[E|Fs],Fs)).

% select(E0, [E0|Es], Es).
% select(E0, [E|Es0], [E|Es]) :-
%     select(E0, Es0, Es).

'@nselect'(_, s(N0,[E|Es0],[E|Es]), s(N,Es0,Es)) :-
    '$integer_add'(1, N0, N).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

nselect(N, Es0, Es) --> [E], { nselect(N, E, Es0, Es) }.


test :-
    list_length(Es0, N),
    portray_clause(user_error, N),
    list_equisized(Es0, Fs0),
    rank(R, Es0, Es),
    unrank(R, Fs0, Fs),
    Fs = Es0,
    '$unique_variables'(Fs0+Es, Fs0),
    \+ '$unique_variables'(Fs0, Fs0),
    halt(1).
