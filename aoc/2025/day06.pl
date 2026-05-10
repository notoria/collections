:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- include("tools").

dedup_space([], []).
dedup_space([' ',' '|Cs0], Cs) :-
    !,
    dedup_space([' '|Cs0], Cs).
dedup_space([C|Cs0], [C|Cs]) :-
    dedup_space(Cs0, Cs).

space_comma(C0, C) :-
    if_(C0=' ', C = (','), C = C0).

whitespace(Cs, Es) :-
    phrase(map(split(' '), Es), Cs).

number_from_chars(Cs, N) :-
    number_chars(N, Cs).

compute1(Css0, N) :-
    list_append(Css, [[Op]], Css0),
    list_map(number_from_chars, Css, Ns),
    '@compute1'(Op, Ns, N).

'@compute1'(+, [N0|Ns0], N) :-
    list_foldl('$integer_add', Ns0, N0, N).
'@compute1'(*, [N0|Ns0], N) :-
    list_foldl('$integer_mul', Ns0, N0, N).

part1 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/06"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/06"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(dedup_space, Ls0, Ls1),
    % list_map(list_map(space_comma), Ls1, Ls),
    list_map(whitespace, Ls1, Ls),
    list_transpose(Ls, Ts),
    % portray_clause(user_error, Ts),
    list_map(compute1, Ts, Ns),
    list_foldl('$integer_add', Ns, 0, N),
    portray_clause(user_error, N),
    false.

no_uniques(Cs) --> { list_map(=(_), Cs) }, !.
no_uniques(Cs) --> [Cs].

number_from_chars2(Cs0, N) :-
    % portray_clause(user_error, Cs0),
    list_append(Cs0, "\n.", Cs),
    term_from_chars(N, [], Cs, []).

compute2(Ns, [Op], N) :-
    '@compute2'(Op, Ns, N).

'@compute2'(+, [N0|Ns], N) :-
    list_foldl('$integer_add', Ns, N0, N).
'@compute2'(*, [N0|Ns], N) :-
    list_foldl('$integer_mul', Ns, N0, N).

part2 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/06"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/06"), !,
    phrase(map(line, Ls0), Cs0),
    list_append(Ls, [Os0], Ls0),
    dedup_space(Os0, Os1),
    whitespace(Os1, Os),
    list_transpose(Ls, Ts0),
    % portray_clause(user_error, Ts0),
    list_equisized(Ls, Spaces),
    list_map(=(' '), Spaces),
    phrase(map(split(Spaces), Tss), Ts0),
    % phrase(split("   ", Ts0), Tss),
    % phrase(map(no_uniques, Ts0), Ts),
    list_map(list_map(number_from_chars2), Tss, Nss),
    % portray_clause(user_error, Nss),
    % portray_clause(user_error, Os),
    list_map(compute2, Nss, Os, Ns),
    list_foldl('$integer_add', Ns, 0, N),
    portray_clause(user_output, N),
    false.
