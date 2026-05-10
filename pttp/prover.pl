/*
    First, the various operators.
*/

:- op(100, fy, neg).
:- op(110, yfx, and).
:- op(120, yfx, or).
:- op(130, xfy, imp).
:- op(130, xfy, iff).

/*
    Next, a classification of formula types,
    and instances.
*/

type(X and Y, conj, X, Y).
type(neg(X and Y), disj, neg X, neg Y).
type(X or Y, disj, X, Y).
type(neg(X or Y), conj, neg X, neg Y).
type(X imp Y, disj, neg X, Y).
type(neg(X imp Y), conj, X, neg Y).
type(X iff Y, disj, X and Y, neg X and neg Y).
type(neg(X iff Y), disj, X and neg Y, neg X and Y).
type(neg (neg (X)), doub, X, _).

/*
Now the heart of the matter.
thm(Lambda, Gamma) :-
the sequent Lambda --> Gamma is provable.
*/

% thm(Lambda, Gamma) :-
%     writeq([Lambda, Gamma]), nl,
%     false.
thm(Lambda, [Doubleneg|Gamma]) :-
    type(Doubleneg, doub, X, _), !,
    thm(Lambda, [X|Gamma]).
thm(Lambda, [Beta|Gamma]) :-
    type(Beta, disj, Beta1, Beta2), !,
    thm(Lambda, [Beta1,Beta2|Gamma]).
thm(Lambda, [Alpha|Gamma]) :-
    type(Alpha, conj, Alpha1, Alpha2), !,
    thm(Lambda, [Alpha1|Gamma]), !,
    thm(Lambda, [Alpha2|Gamma]).
thm([L1|Lambda], [L2|_]) :-
    (L1 = L2, ! ; thm(Lambda, [L2])).
thm(Lambda, [neg L|Gamma]) :-
    thm([L|Lambda], Gamma), !.
thm(Lambda, [L|Gamma]) :-
    thm([neg L|Lambda], Gamma), !.

/*
    Finally, the driver.
*/

tautology(X) :-
    thm([], [X]).

% Test.
proposition(P) --> [P].
proposition(neg P) --> [neg], proposition(P).
proposition(P0 and P) --> [and], proposition(P0), proposition(P).
proposition(P0 or P) --> [or], proposition(P0), proposition(P).
proposition(P0 imp P) --> [imp], proposition(P0), proposition(P).
proposition(P0 iff P) --> [iff], proposition(P0), proposition(P).

generate(N, P) :-
    length(Ts, N),
    phrase(proposition(P), Ts),
    '$unique_variables'(P, Vs0),
    bindings(Vs0),
    term_variables(Vs0, Vs),
    length(Vs, Vn),
    findall(V, name(Vn, V), Vs).

name(N, A) :-
    between(1, N, K),
    number_chars(K, Cs),
    atom_chars(A, [p|Cs]).

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    list_map(=(A), Cs),
    bindings(Bs).

test :-
    call_nth(generate(_, P), N),
    thm([], [P]),
    portray_clause(user_output, N-P),
    false.
