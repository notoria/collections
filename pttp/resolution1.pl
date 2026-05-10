:- include("closure").
:- library("dcg").
:- library("list").

:- op( 600, yfx, =>).
:- op( 600, xfx, <=>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400,  fy, ~).


disj(A) --> { \+ subsumes(_\/_, A) }, !, [A].
disj(A0\/A) --> disj(A0), disj(A).

conj(A) --> { \+ subsumes(_/\_, A) }, !, [A].
conj(A0/\A) --> conj(A0), conj(A).

% conj_(A, As, As) -->
%     [A], { \+ subsumes(_/\_, A) }.
% conj_(A0/\A, [_|As0], As) -->
%     conj_(A0, As0, As1), conj_(A, As1, As).

disj_(F, C) :-
    phrase(disj(F), C).

conj_(F, C) :-
    phrase(conj(F), C).

% refute(F, Cs0, Cs) :-
%     phrase(conj(F), Ds0),
refute(Fs, Cs0, Cs) :-
    Fs = Ds0,
%
    list_map(disj_, Ds0, Ds1),
    list_map(sort, Ds1, Ds2),
    sort(Ds2, Ds3),
    phrase(non_trivial(Ds3), Ds4),
    acyclic(Ds4),
    phrase(unvariants(Ds4), Cs0),
    closure0(refute_, Cs0, Cs),
    writeq(Cs), nl,
    refute_(Cs, Cs), !.

cpair(~A0, A) :-
    A0 = A.
cpair(A0, ~A) :-
    A0 = A.

unvariants([]) --> [].
unvariants([C0|Cs]) --> { list_element(Cs, C), variant(C, C0) }, !, unvariants(Cs).
unvariants([C0|Cs]) --> { copy_term(C0, C) }, [C], unvariants(Cs).

non_trivial([]) --> [].
non_trivial([C|Cs]) --> non_trivial_(C), non_trivial(Cs).

non_trivial_(C) --> { list_element(C, L0), list_element(C, ~L1), L0 == L1 }, !.
non_trivial_(C) --> [C].

resolvent_(C0, C1, C) :-
    list_select(L0, C0, C2),
    list_select(L1, C1, C3),
    cpair(L0, L1),
    acyclic(L0-L1),
    list_append(C2, C3, C4),
    phrase(non_trivial_(C4), [C5]), % Fails if the resolvent is trivial.
    sort(C5, C).

% resolvent_(C0, C1) -->
%     {   list_select(L0, C0, C2),
%         list_select(L1, C1, C3),
%         cpair(L0, L1),
%         list_append(C2, C3, C4),
%         phrase(non_trivial_(C4), [C5]), % Fails if the resolvent is trivial.
%         sort(C5, C)
%     },
%     [C].

refute_(Cs0, Cs) :-
    list_element(Cs0, C0),
    list_element(Cs0, C1),
    copy_term(C0-C1, D0-D1),
    resolvent_(D0, D1, C),
    \+ (list_element(Cs0, C2), variant(C2, C)),
    sort([C|Cs0], Cs2),
    % phrase(resolvent_(C0, C1), Cs1, Cs0),
    % sort(Cs1, Cs2),
    Cs0 \= Cs2, !,
    Cs = Cs2.
refute_(Cs, Cs).
