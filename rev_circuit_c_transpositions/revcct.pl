:- use_module(library(between)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

gate(nop, 0).
gate(not, 1).

nop.

not(['0'], ['1']).
not(['1'], ['0']).

n_apply([S|Seq], Func, 0, [T|Seq]) :-
    gate(Func, 1),
    call(Func, S, T).
n_apply([S|Seq0], Func, Index0, [S|Seq]) :-
    Index0 #> 0,
    Index #= Index0 - 1,
    n_apply(Seq0, Func, Index, Seq).

m_apply(state(_, _, _, 0)) --> [].
m_apply(S0) --> [S], {
    S0 = state(Seq0, _, _, C0),
    C0 #> 0,
    C #= C0 - 1,
    length(Seq0, N1),
    N #= N1 - 1,
    between(0, N, Index),
    n_apply(Seq0, Func, Index, Seq),
    S = state(Seq, Func, Index, C)
    }, m_apply(S).

% partition(Ls, M, Ss, Bs) :-
%     partition_(Ls, M, [], [], Ss, Bs).
% partition_([], _, Ss, Bs, Ss, Bs).
% partition_([L|Ls], M, Ss0, Bs0, Ss, Bs) :-
%     L #=< M,
%     writeq('inf: '), writeq(Ls), writeq(Ss0), writeq(Bs0), nl,
%     partition_(Ls, M, [L|Ss0], Bs0, Ss, Bs).
% partition_([L|Ls], M, Ss0, Bs0, Ss, Bs) :-
%     L #> M,
%     writeq(sup), nl,
%     partition_(Ls, M, Ss0, [L|Bs0], Ss, Bs).

map(Data0, FI, Data) :-
    [Func|Indices] = FI,
    maplist(id_pair, Indices, PIndices1),
    keysort(PIndices1, PIndices),
    maplist(id_pair, OIndices, PIndices),
    list_pairs(Data0, OIndices, Pairs, Head),
    % first_to_list(Indices, Pairs, Vs),
    maplist(first_value(Pairs), Indices, Vs),
    length(Vs, N),
    gate(Func, N),
    call(Func, Vs, Ws),
    maplist(change_first_value(Pairs), Indices, Ws, Pairs1),
    keysort(Pairs1, Pairs2),
    list_pairs(Data, OIndices, Pairs2, Head).

id_pair(L, L-L).
% make_pairs(Ls, Pairs) :-
%     make_pairs_(Ls, [], Pairs).
% make_pairs_([], Pairs, Pairs).
% make_pairs_([L|Ls], Pairs0, Pairs) :-
%     make_pairs_(Ls, [L-L|Pairs0], Pairs).

first_value(Pairs, O, V) :-
    select(O-[V|_], Pairs, _).

change_first_value(Pairs0, O, W, O-[W|Vs]) :-
    select(O-[_|Vs], Pairs0, _).

first_to_list(Order, Pairs, Vs) :-
    first_to_list_(Order, Pairs, [], Vs).
first_to_list_([], _, Vs, Vs).
first_to_list_([O|Order], Pairs0, Vs0, Vs) :-
    select(O-[V|_], Pairs0, Pairs),
    first_to_list_(Order, Pairs, [V|Vs0], Vs).

list_pairs(Ls, Indices, Pairs, Head) :-
    reverse(Indices, RevIndices),
    list_pairs_(Ls, RevIndices, [], Pairs, Head).
list_pairs_(Head, [], Pairs, Pairs, Head).
list_pairs_(Ls0, [I|RevIndices], Pairs0, Pairs, Head) :-
    length(Ls, I),
    append(Ls, Ls2, Ls0),
    list_pairs_(Ls, RevIndices, [I-Ls2|Pairs0], Pairs, Head).
