:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
chain_(R, Vs) :- chain(R, Vs).

% :- use_module(library(clpfd)).
% :- use_module(library(dcg/basics)).
% chain_(R, Vs) :- chain(Vs, R).
% :- op(950, fx, *).
% *(_).

dobble(S, N, Cs) :-
    length(_, S),
    S #> 0,
    M #= S^2-S+1,
    N in 1..M,
    labeling([min(N)], [N]),
    length(Cs, N),
    length(C0, S),
    Cs = [C0|_],
    maplist(same_length(C0), Cs),
    lex_chain(Cs),
    append(Cs, Vs),
    Vs ins 1..M,
    % maplist(chain(#<), Cs),
    maplist(chain_(#<), Cs),
    findall(
        A-B,
        ([A,B] ins 1..M, A #< B, labeling([min(A), min(B)], [A,B])),
        Ps
    ),
    * (socialization(M, Cs), labeling([ff], Vs)),
    foldl(card_, Cs, Ps, _).

card_([N0,N|Ns], Ps0, Ps) :-
    false,
    append(_, [N0-N|Ps1], Ps0),
    card__(Ps1, N, Ns),
    writeq([N0,N|Ns]-Ps0), nl,
    \+ (
        append(_, [M0|Ms0], [N0,N|Ns]),
        append(_, [M|_], Ms0),
        \+ member(M0-M, Ps0)
    ),
    shrink_([N0,N|Ns], Ps0, Ps).
card_(Ns, Ps0, Ps) :-
    % member(N-_, Ps0),
    pairs_keys_values(Ps0, Ks0, _),
    sort(Ks0, Ks),
    member(N, Ks),
    [N|Ns0] = Ns,
    subcard(Ps0, Ns0, [N], Ns),
    % writeq(Ns), nl,
    shrink_(Ns, Ps0, Ps).

subcard(_, [], Ns, Ns).
% subcard(Ps0, [_,_|Ms], [], Ns) :-
%     false,
%     append(_, [N0-N|Ps1], Ps0),
%     subcard(Ps1, Ms, [N0,N], Ns).
subcard(Ps0, [_|Ms], Ns0, Ns) :-
    % last(Ns0, N0),
    append(_Ns0, [N0], Ns0),
    append(Qs0, [N0-N1|Ps1], Ps0),
    % \+ (member(N, Ns0), \+ member(N-N1, Ps0)),
    \+ (Qs0 = [_|_], member(N, _Ns0), \+ member(N-N1, Qs0)),
    append(Ns0, [N1], Ns1),
    subcard(Ps0, Ms, Ns1, Ns).

last([L|Ls], L0) :-
    last(Ls, L, L0).
last([], L, L).
last([L|Ls], _, L0) :-
    last(Ls, L, L0).

card__(_, _, []).
card__(Ps0, N0, [N|Ns]) :-
    append(_, [N0-N|Ps], Ps0),
    card__(Ps, N, Ns).

shrink_(Ns0, Ps0, Ps) :-
    select(A-B, Ps0, Ps1),
    append(_, [A|Ns], Ns0),
    append(_, [B|_], Ns), !,
    shrink_(Ns0, Ps1, Ps).
shrink_(_, Ps, Ps).

socialization(M, Cards) :-
    phrase(sorted_pairs(Cards), Ps),
    unique_id_table(M, Table),
    maplist(pair_triple, Ps, PsIDs, IDs),
    tuples_in(PsIDs, Table),
    all_different(IDs),
    * all_distinct(IDs).

pair_triple(A-B, [A,B,ID], ID).

unique_id_table(M, Ts) :-
    [A,B] ins 1..M,
    ID #= A*(M-1)+B,
    A #< B,
    findall([A,B,ID], label([A,B]), Ts).

sorted_pairs([]) --> [].
sorted_pairs([Ns|Nss]) --> groups(Ns), sorted_pairs(Nss).

groups([]) --> [].
groups([N|Ns]) --> pairs(N, Ns), groups(Ns).

pairs(_, []) --> [].
pairs(N0, [N|Ns]) --> [N0-N], pairs(N0, Ns).
