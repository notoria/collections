:- library("dcg").
:- library("list").


% Source: https://news.ycombinator.com/item?id=40010066
% Source: https://mathstodon.xyz/@two_star/112242224494626411


state(S), [S] --> [S].
state(S0, S), [S] --> [S0,S].

id(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

split0(Es0, Es) :-
    list_equisized([_|Es0], Es),
    '@split0'(Es0, Es).
    % all_distinct(Es).

'@split0'([], []).
'@split0'([E|Es], [A,B|Es]) :-
    between(1, E, A),
    '$integer_add'(A, B, E),
    B @> 0.
    % dif(A, B).
'@split0'([E|Es0], [E|Es]) :-
    '@split0'(Es0, Es).

merge0(Es0, Es) :-
    list_equisized(Es0, [_|Es]),
    '@merge0'(Es0, Es).
    % all_distinct(Es).

'@merge0'([], []).
'@merge0'([A,B|Es], [E|Es]) :-
    '$integer_add'(A, B, E).
'@merge0'([E|Es0], [E|Es]) :-
    '@merge0'(Es0, Es).

split --> state(S0, S), { split0(S0, S) }.

merge --> state(S0, S), { merge0(S0, S) }.

limit(L) --> state(S), { list_map(@>=(L), S) }.

all_distinct([]).
all_distinct([E|Es]) :-
    list_map(dif(E), Es),
    all_distinct(Es).

all_distinct --> state(S), { all_distinct(S) }.

unique(Qs, [Q|Qs]) --> state(Q), { \+ list_element(Qs, Q) }.

solver(Es0, Es) -->
    { list_reversed(Es0, Es), [M0|_] = Es0, list_foldl(max, Es0, M0, M) },
    state(Es0),
    loop(M, [Es0]),
    state(Es).

% loop(_, Qs) --> { writeq(Qs), nl, '$stream_flush'(user_output), false }.
loop(M, _) --> [].
loop(M, Qs0) --> solve, limit(M), all_distinct, unique(Qs0, Qs), loop(M, Qs).

solve --> split.
solve --> merge.

edge(M0, Es0, Es) -->
    { list_foldl(max, Es0, M0, M) },
    state(Es0),
    solve, limit(M), all_distinct,
    state(Es).

unsplittable(Es0) -->
    { [M0|_] = Es0, list_foldl(max, Es0, M0, M) },
    state(Es0),
    split,
    limit(M),
    all_distinct, !,
    { false }.
unsplittable(_) --> [].

unmergeable(Es0) -->
    { [M0|_] = Es0, list_foldl(max, Es0, M0, M) },
    state(Es0),
    merge,
    limit(M),
    all_distinct, !,
    { false }.
unmergeable(_) --> [].

max(E, S0, S) :-
    '$term_compare'(_, E, S0, _, S).


search :-
    call_nth(repeat, N),
    list_length(Ns0, N),
    list_chain(succ, [0|Ns0]),
    list_reversed(Ns0, Ns),
    between(2, N, En),
    list_length(Es0, En),
    Es0 = [N|_],
    list_split(Ns, Es0, _),
    % list_foldl(list_select, Es, Es0, []),
    Es = Es0,
    phrase(unmergeable(Es), _, _),
    \+ phrase(solver(Es, _), _, _),
    writeq(Es), nl, '$stream_flush'(user_output),
    false.
