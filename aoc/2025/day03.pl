:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- include("tools").

number_from_char(C, N) :-
    number_chars(N, [C]).

'@b10'(D, S0, S) :-
    S is S0*10+D.

b10([D|Ds], N) :-
    list_foldl('@b10', [D|Ds], 0, N).

maximum([E0|Es], E) :-
    list_foldl('$integer_max', Es, E0, E).

max(_Ds0, []).
max(Ds0, [D|Ds]) :-
    list_equisized(Ds, Ds1),
    list_append(Ds2, Ds1, Ds0),
    maximum(Ds2, D),
    once(list_append(_, [D|Ds3], Ds0)),
    max(Ds3, Ds).

part1 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/03"), !,
    phrase(map(line, Ls), Cs0),
    list_map(list_map(number_from_char), Ls, Nss),
    list_equisized(Nss, Mss),
    list_length(Es, 2),
    list_map(list_equisized(Es), Mss),
    list_map(max, Nss, Mss),
    list_map(b10, Mss, Ms),
    list_foldl('$integer_add', Ms, 0, S),
    portray_clause(user_output, S),
    false.

part2 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/03"), !,
    phrase(map(line, Ls), Cs0),
    list_map(list_map(number_from_char), Ls, Nss),
    list_equisized(Nss, Mss),
    list_length(Es, 12),
    list_map(list_equisized(Es), Mss),
    list_map(max, Nss, Mss),
    list_map(b10, Mss, Ms),
    list_foldl('$integer_add', Ms, 0, S),
    portray_clause(user_output, S),
    false.
