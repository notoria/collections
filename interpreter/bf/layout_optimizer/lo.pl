:- library("avlt").
:- library("dcg").
:- library("list").
:- library("reif").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

pair_key_value(K-V, K, V).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Optimizer
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

'@split'(I, [I0|Is0], Is) -->
    { list_map(list_element("><"), [I0,I]) }, !,
    { list_append([I0|Is0], [I], Is) }.
'@split'(I, [I0|Is0], Is) -->
    { list_element("><", I0) }, !,
    { Is = [I] },
    [[I0|Is0]].
'@split'(I, [I0|Is0], Is) -->
    { list_element("><", I) }, !,
    { Is = [I] },
    [[I0|Is0]].
'@split'(I, [I0|Is0], Is) -->
    { list_append([I0|Is0], [I], Is) }.

type(Is0, Is) :-
    list_map(list_element("><"), Is0), !,
    Is = m(Is0).
type(Is0, o(Is)) :-
    list_map(dif(>), Is0),
    list_map(dif(<), Is0),
    Is = Is0.

split([], []).
split([I0|Is0], Iss) :-
    phrase((foldl('@split', Is0, [I0], Is), [Is]), Iss0),
    list_map(type, Iss0, Iss).

location('>', P0, P) :-
    '$integer_add'(1, P0, P).
location('<', P0, P) :-
    '$integer_add'(1, P, P0).
location('+', P, P).
location('-', P, P).
location(',', P, P).
location('.', P, P).
location('[', P, P).
location(']', P, P).

location(m(Is), L0, L) -->
    { list_foldl(location, Is, L0, L) }.
    % [m(Is)].
location(o(Is), L, L) -->
    [o(Is,L)].

location(Iss0, Iss) :-
    phrase(foldl(location, Iss0, 0, _), Iss).

% cell(m(_)) --> [].
cell(o(_,N)) --> [N].

cells(Iss, Ns) :-
    phrase(map(cell, Iss), Ns0),
    '$uniques'(Ns0, Ns).

'@map'(L0-L, T0, T) :-
    avlt_insert(L0, L, T0, T).

map(Ls0, T) :-
    list_equisized(Ls0, Ls1),
    Ls1 = [0|_], list_chain(succ, Ls1),
    list_equisized(Ls0, Ls),
    list_foldl(list_select, Ls, Ls1, []),
    list_equisized(Ls0, LLs),
    list_map(pair_key_value, LLs, Ls0, Ls),
    avlt_empty(T0), list_foldl('@map', LLs, T0, T).

'@motion'(>, In) -->
    { list_length(Is, In), list_map(=(<), Is) },
    map(identity, Is).
'@motion'(=,  0) --> [].
'@motion'(<, In) -->
    { list_length(Is, In), list_map(=(>), Is) },
    map(identity, Is).


'@code'(T, o(Is,L1), L0, L) -->
    {   avlt_search(T, L1, L),
        '$integer_add'(D0, L0, L),
        '$term_compare'(O, 0, D0, _, _),
        '$integer_abs'(D0, D)
    },
    '@motion'(O, D),
    map(identity, Is).

code(T, Iss0, Is) :-
    phrase(foldl('@code'(T), Iss0, 0, _), Is).

optimize(Is0, Is) :-
    split(Is0, Iss0),
    location(Iss0, Iss1),
    cells(Iss1, Ns),
    % portray_clause(user_error, Ns),
    map(Ns, T),
    code(T, Iss1, Is).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").

clean(C) --> { list_map(@\=(C), "+-<>.,[]") }, !.
clean(C) --> [C].

chars(Cs) :-
    '$stream_get'(char, stream(0), C), !,
    Cs = [C|Cs0],
    chars(Cs0).
chars([]).

optimize :-
    % '$stream_get'(chars(_), stream(0), Cs),
    chars(_Is0), phrase(map(clean, _Is0), Is0),
    findall(N-Is, (optimize(Is0, Is), list_length(Is, N)), Iss0),
    list_sorted(@<, Iss0, Iss),
    [N-_|_] = Iss,
    list_element(Iss, N-Is),
    portray_clause(user_output, Is),
    false.

test :-
    % Is0 = ",>>,<<,",
    Is0 = "+>+>>+<+<+",
    findall(N-Is, (optimize(Is0, Is), list_length(Is, N)), Iss0),
    list_sorted(@<, Iss0, Iss),
    [N-_|_] = Iss,
    list_element(Iss, N-Is),
    portray_clause(user_output, Is),
    false.
