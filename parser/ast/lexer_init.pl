:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pio)).
:- use_module(library(format)).
:- use_module(lexer).


check0 :-
    %phrase_from_file(seq(Ss), 'parser.pl'),
    phrase_from_file(seq(Ss), '/tmp/clpz.pl'),
    append(_, Cs0, Ss),
    write('checking...'), nl, nl,
    phrase(lexer:read_term(Ts), Cs0, Cs),
    % append(Cs1, Cs, Cs0),
    % portray_clause(Cs1), nl,
    portray_clause(Ts), nl,
    % write(Cs0), nl,
    % write(Cs), nl,
    true.

check :-
    % phrase_from_file(seq(Ss), 'parser.pl'),
    % phrase_from_file(seq(Ss), '/tmp/clpz_header.pl'),
    phrase_from_file(seq(Ss), '/tmp/clpz.pl'),
    check(Ss).

check(Cs0) :-
    length(Ls, 16),
    append(Ls, _, Cs0),
    write(['checking...', Ls]), nl, nl,
    phrase(lexer:read_term(Ts), Cs0, Cs),
    portray_clause(Ts), nl,
    % portray_clause(Cs), nl,
    check(Cs).


