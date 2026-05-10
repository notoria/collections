:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- include("tools").

range(T) -->
    % map(identity, Cs0), "\n", !,
    line(Cs0),
    {   dif(Cs0, []), list_map(dif('\n'), Cs0),
        list_append(Cs0, ".", Cs),
        term_from_chars(T, [], Cs, []),
        T = (_-_)
    }.

integer(T) -->
    % map(identity, Cs0), "\n", !,
    line(Cs0),
    {   dif(Cs0, []), list_map(dif('\n'), Cs0),
        list_append(Cs0, ".", Cs),
        term_from_chars(T, [], Cs, []),
        integer(T)
    }.

valid1(Rs, Is) :-
    list_element(Is, I),
    once((list_element(Rs, A-B), A @=< I, I @=< B)).

part1 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/05"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/05"), !,
    phrase((map(range, Rs), "\n", map(integer, Is)), Cs0),
    % portray_clause(user_error, Rs-Is),
    countall(valid1(Rs, Is), N),
    portray_clause(user_output, N),
    false.

diff(L-U, D) :-
    '$integer_add'(D, L, U).

valid2(Rs0, N) :-
    sort(Rs0, [R1|Rs1]),
    phrase(foldl(merge, Rs1, R1, R), Rs, [R]),
    % portray_clause(user_error, Rs1-Rs),
    list_length(Rs, N0),
    list_map(diff, Rs, Ds),
    list_foldl('$integer_add', Ds, N0, N).

merge(L1-U1, L0-U0, L-U) -->
    { L1-U1 @< L0-U0 }, !,
    merge(L0-U0, L1-U1, L-U).
% merge(L1-U1, L0-U0, L-U) -->
%     { portray_clause(user_error, [L1-U1,L0-U0]), false }.
merge(L1-U1, L0-U0, L-U) -->
    { U0 @< L1, D is L1-U0, D @> 1 }, !,
    { L-U = L1-U1 },
    [L0-U0].
merge(L1-U1, L0-U0, L-U) -->
    { U0 @=< L1 }, !,
    { L-U = L0-U1 }.
merge(L1-U1, L0-U0, L-U) -->
    { U0 @> L1 }, !,
    { L = L0, U is max(U0,U1) }.


part2 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/05"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/05"), !,
    phrase((map(range, Rs), "\n", map(integer, _Is)), Cs0),
    % portray_clause(user_error, Rs-Is),
    valid2(Rs, N),
    portray_clause(user_output, N),
    false.
