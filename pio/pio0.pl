:- module(pio0, [phrase_from_file/2,phrase_to_file/2]).
:- use_module(library(dcgs)).
:- use_module(library(iso_ext)).
:- use_module(library(lists)).
:- use_module(library(freeze)).

get_chars(S, Cs0) :-
    get_char(S, C),
    (   C == end_of_file
    ->  Cs0 = []
    ;   [C|Cs] = Cs0,
        get_chars(S, Cs)
    ).

:- meta_predicate(phrase_from_file(2,?)).

% phrase_from_file(NT, File) :-
%     open(File, read, S),
%     % call_cleanup('$get_n_chars'(S, _, Chars), close(S)),
%     call_cleanup(get_chars(S, Chars), close(S)),
%     phrase(NT, Chars).
phrase_from_file(NT, File) :-
    bb_put(eof, false),
    Os = [type(text),reposition(false),eof_action(eof_code)],
    open(File, read, S, Os),
    % freeze(Chars, passive_reader(S, Chars)),
    freeze(Chars, active_reader(S, Chars)),
    call_cleanup(phrase(NT, Chars), close(S)).

passive_reader(_, []).
passive_reader(S, [C|Cs]) :-
    get_char(S, C0),
    C0 \== end_of_file,
    C = C0,
    freeze(Cs, passive_reader(S, Cs)).

active_reader(S, Cs0) :-
    peek_char(S, C0),
    (   (C0 == end_of_file ; bb_get(eof, true))
    ->  bb_put(eof, true),
        Cs0 = []
    ;   Cs0 = [C0|Cs],
        get_char(S, _),
        freeze(Cs, active_reader(S, Cs))
    ).

:- meta_predicate(phrase_to_file(2,?)).

% phrase_to_file(NT, File) :-
%     phrase(NT, Chars),
%     open(File, write, S),
%     call_cleanup(maplist(put_char(S), Chars), close(S)).
phrase_to_file(NT, File) :-
    Os = [type(text),reposition(false),eof_action(eof_code)],
    open(File, write, S, Os),
    freeze(Chars, writer(S, Chars)),
    call_cleanup(phrase(NT, Chars), close(S)).

writer(_, []).
writer(S, [C|Cs]) :-
    put_char(S, C),
    freeze(Cs, writer(S, Cs)).
