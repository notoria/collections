:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- include("tools").

invalid1(ID) :-
    number_chars(ID, Cs),
    list_length(Cs, N),
    N mod 2 =:= 0,
    Ln is N div 2,
    list_length(Ls, Ln),
    list_append(Ls, Ls, Cs).

invalids1(Es, ID) :-
    list_element(Es, L-U),
    between(L, U, ID),
    invalid1(ID).

% slow
part1 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/02"), !,
    phrase(map(line, [L]), Cs0),
    list_append(["[",L,"]."], Cs1),
    term_from_chars(Es, [], Cs1, []),
    % portray_clause(user_error, Es),
    findall(ID, invalids1(Es, ID), IDs),
    list_foldl('$integer_add', IDs, 0, S),
    portray_clause(user_output, S),
    false.

invalid2(ID) :-
    number_chars(ID, Cs),
    list_length(Cs, N),
    N0 is N-1,
    between(1, N0, Ln),
    N mod Ln =:= 0,
    En is N div Ln,
    list_length(Ls, Ln),
    list_length(Ess, En),
    list_map(=(Ls), Ess),
    list_append(Ess, Cs), !.

invalids2(Es, ID) :-
    list_element(Es, L-U),
    between(L, U, ID),
    invalid2(ID).

% slow
part2 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/02"), !,
    phrase(map(line, [L]), Cs0),
    list_append(["[",L,"]."], Cs1),
    term_from_chars(Es, [], Cs1, []),
    % portray_clause(user_error, Es),
    findall(ID, invalids2(Es, ID), IDs),
    list_foldl('$integer_add', IDs, 0, S),
    portray_clause(user_output, S),
    false.
