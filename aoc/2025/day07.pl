:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- include("tools").

part1 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "examples/07"), !,
    % phrase_from_file(map(identity, Cs0), [type(text)], "inputs/07"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(portray_clause(user_error), Ls0),
    false.
