:- use_module(library(lists), [maplist/2]).
:- set_prolog_flag(double_quotes, chars).

term_from_chars(T, Os, [C0|Cs0], Cs) :-
    Cs1 = [C0|Cs0],
    copy_term(Os, Os0),
    '@term_from_chars'(T0, Os0, Cs1),
    append(Cs1, "\n.", Ds), catch('@term_from_chars'(_, [], Ds), error(syntax_error(_),_), false),
    \+ \+ T0-Os0 = T-Os,
    copy_term(Os, Os1),
    Cs2 = [_|_],
    append(Cs2, Cs3, Cs1),
    list_last(Cs2, '.'),
    catch('@term_from_chars'(T1, Os1, Cs2), error(syntax_error(_),_), false),
    subsumes_term(T0, T1), subsumes_term(T1, T0),
    !,
    T-Os = T0-Os0,
    Cs = Cs3.

'@term_from_chars'(T, Os, Cs) :-
    Os0 = [type(text),reposition(false),encoding('UTF-8')],
    open('/tmp/sicstus_buffer', write, S0, Os0),
    call_cleanup(maplist(put_char(S0), Cs), close(S0)),
    open('/tmp/sicstus_buffer',  read, S1, Os0),
    call_cleanup(     read_term(S1, T, Os), close(S1)).

list_last([E|Es], E0) :-
    '@list_last'(Es, E, E0).

'@list_last'([], E, E).
'@list_last'([E|Es], _, E0) :-
    '@list_last'(Es, E, E0).


term_to_chars(T, Os, Cs0, Cs) :-
    Os0 = [type(text),reposition(false),encoding('UTF-8')],
    open('/tmp/sicstus_buffer', write, S0, Os0),
    call_cleanup( write_term(S0, T, Os), close(S0)),
    open('/tmp/sicstus_buffer',  read, S1, Os0),
    call_cleanup('@get_chars'(S1, Ds0, Ds), close(S1)),
    !,
    Cs0 = Ds0,
    Cs = Ds.

'@get_chars'(S, Cs0, Cs) :-
    get_char(S, C),
    C \== end_of_file, !,
    [C|Cs1] = Cs0,
    '@get_chars'(S, Cs1, Cs).
'@get_chars'(_, Cs, Cs).
