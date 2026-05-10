:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pio)).

:- use_module(lexer).

test :-
    Files = [
        'hello.t', 'phoenix_number.t', 'all_symbols.t', 'test_case_4.t',
        'count.t', '100_doors.t', 'negative_tests.t'
    ],
    member(File, Files),
    phrase_from_file(lexer:seq(Text), File),
    lexer:tokens(Text, RevTs),
    reverse(RevTs, Ts),
    maplist(output, Ts), nl,
    false.
test.

output(token(Line, Col, Id)) :-
    write(Line), write(' '),
    write(Col), write(' '),
    Id =.. [N0|Args],
    lexer:printer(N0, N),
    write(N),
    (   N \= 'Identifier', Args = [A] ->
        write(' '), write(A)
    ;   N = 'Identifier', Args = [A] ->
        write(' '), maplist(write, A)
    ;   true
    ),
    nl.
