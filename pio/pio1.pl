:- module(pio0, [phrase_from_file/2,phrase_to_file/2]).
:- use_module(library(dcgs)).
:- use_module(library(iso_ext)).
:- use_module(library(lists)).
:- use_module(library(freeze)).
:- use_module(library(format)).

get_chars(S, Cs0) :-
    get_char(S, C),
    (   C == end_of_file
    ->  Cs0 = []
    ;   [C|Cs] = Cs0,
        get_chars(S, Cs)
    ).

:- meta_predicate(phrase_from_file(2,?)).

% phrase_from_file(NT, File) :-
%     Os = [type(text),reposition(true),eof_action(eof_code)],
%     open(File, read, S, Os),
%     % call_cleanup('$get_n_chars'(S, _, Chars), close(S)),
%     call_cleanup(get_chars(S, Chars), close(S)),
%     phrase(NT, Chars).
% phrase_from_file(NT, File) :-
%     % bb_put(eof, false),
%     Os = [type(text),reposition(true),eof_action(eof_code)],
%     open(File, read, S, Os),
%     % freeze(Chars, passive_reader(S, Chars)),
%     % freeze(Chars, active_reader_fixed(S, Chars)),
%     freeze(Chars, active_reader(S, Chars)),
%     call_cleanup(phrase(NT, Chars), close(S)).
phrase_from_file(NT, File) :-
    Os = [type(text),reposition(true),eof_action(eof_code)],
    open(File, read, S, Os),
    stream_property(S, end_of_stream(E)),
    stream_property(S, position(P)),
    freeze(Chars, reader(S, E, P, Chars)),
    call_cleanup(phrase(NT, Chars), close(S)).

passive_reader(_, []).
passive_reader(S, [C|Cs]) :-
    get_char(S, C0),
    C0 \== end_of_file,
    C = C0,
    freeze(Cs, passive_reader(S, Cs)).

active_reader_fixed(S, Cs0) :-
    peek_char(S, C0),
    (   (C0 == end_of_file ; bb_get(eof, true))
    ->  Cs0 = []
    ;   Cs0 = [C0|Cs],
        get_char(S, _),
        freeze(Cs, active_reader_fixed(S, Cs))
    ).

active_reader(S, Cs0) :-
    peek_char(S, C0),
    (   C0 == end_of_file
    ->  Cs0 = []
    ;   Cs0 = [C0|Cs],
        get_char(S, _),
        freeze(Cs, active_reader(S, Cs))
    ).

reader(_,  at,  _, []).
% reader(S, not, P0, [C|Cs]) :-
%     set_stream_position(S, P0),
%     stream_property(S, end_of_stream(E0)),
%     (   E0 == not
%     ->  true
%     % ;   throw(error(system_error,phrase_from_file/2))
%     ;   throw(error(undefined_behaviour,phrase_from_file/2))
%     % ;   maplist(put_char(user_error), "% unclear situation\n")
%     ),
%     peek_char(S, C0),
%     C0 \== end_of_file,
%     C = C0,
%     get_char(S, _),
%     stream_property(S, end_of_stream(E)),
%     stream_property(S, position(P)),
%     freeze(Cs, reader(S, E, P, Cs)).
reader(S, not, P0, Cs0) :-
    set_stream_position(S, P0),
    stream_property(S, end_of_stream(E0)),
    (   E0 == not
    ->  [C|Cs] = Cs0,
        peek_char(S, C0),
        C0 \== end_of_file,
        C = C0,
        get_char(S, _),
        stream_property(S, end_of_stream(E)),
        stream_property(S, position(P)),
        freeze(Cs, reader(S, E, P, Cs))
    ;   % Undefined Behaviour
        Cs0 = []
    ).

:- meta_predicate(phrase_to_file(2,?)).

% phrase_to_file(NT, File) :-
%     phrase(NT, Chars),
%     Os = [type(text),reposition(true),eof_action(eof_code)],
%     open(File, write, S, Os),
%     call_cleanup(maplist(put_char(S), Chars), close(S)).
phrase_to_file(NT, File) :-
    Os = [type(text),reposition(true),eof_action(eof_code)],
    open(File, write, S, Os),
    freeze(Chars, writer(S, Chars)),
    call_cleanup(phrase(NT, Chars), close(S)).
% phrase_to_file(NT, File) :-
%     Os = [type(text),reposition(true),eof_action(eof_code)],
%     open(File, write, S, Os),
%     % stream_property(S, end_of_stream(E)),
%     % stream_property(S, position(P)),
%     freeze(Chars, writer(S, E, P, Chars)),
%     call_cleanup(phrase(NT, Chars), close(S)).

writer(_, []).
writer(S, [C|Cs]) :-
    put_char(S, C),
    freeze(Cs, writer(S, Cs)).

writer(_, _,  _, []).
writer(S, _, P0, [C|Cs]) :-
    set_stream_position(S, P0),
    put_char(S, C),
    stream_property(S, end_of_stream(E)),
    stream_property(S, position(P)),
    freeze(Cs, writer(S, E, P, Cs)).
