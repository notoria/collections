:- use_module(library(debug)).
:- use_module(library(lists)).

list_count_([], N, N).
list_count_([_|Ls], N0, N) :-
    N1 is N0 + 1,
    list_count_(Ls, N1, N).

min(A, A, M) :- !, A = M.
min(A, B, M) :- A @=< B, !, A = M.
min(_, M, M).

skip_max_list(S, M, Xs0, Xs) :-
    prefix(Prefix, _, Xs0, _),
    list_count_(Prefix, 0, N),
    copy_term(M, M0),
    min(N, M0, S),
    list_count_(Xs1, 0, S), !,
    append(Xs1, Xs, Xs0).

prefix(Prefix, Suffix, Xs0, Xs) :-
    append(Prefix, Xs, Xs0),
    term_variables(Xs0, Vs0),
    prefix_(Prefix, Xs, Suffix),
    term_variables(Xs0, Vs),
    Vs0 == Vs,
    !.

prefix_(Prefix, Xs, Suffix) :-
    nonvar(Xs),
    Xs = [_|_], !,
    Suffix = [_|_],
    append(_, Suffix, Prefix),
    % Suffix \= [],
    append(Suffix, Xs, Xs).
prefix_(_, _, []).

%?- Ls=[4,5,6|Ls], Xs0=[1,2,3|Ls], length(_, M), '$skip_max_list'(S, M, Xs0, Xs), S @=< M, length(Prefix, S), append(Prefix, Xs, Xs0), append(_, Suffix, Prefix), append(Suffix, Xs, Xs).

%?- append(Prefix, Xs, Xs0), append(_, Suffix, Prefix), append(Suffix, Xs, Xs).

%?- '$skip_max_list'(S, M, Xs0, Xs), S =< M, length(Prefix, S), append(Prefix, Xs, Xs0), append(_, Suffix, Prefix), append(Suffix, Xs, Xs).
