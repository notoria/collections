:- set_prolog_flag(double_quotes, chars).
:- use_module(library(lists), [maplist/2]).

charset("\a\b\t\n\v\f\r !""#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~").

element(Es, E) :-
    member(E, Es).

test :-
    charset(Cs0),
    length(Cs, _),
    maplist(element(Cs0), Cs),
    catch(term_from_chars(_, [], Cs, _), error(syntax_error(_),_), false),
    portray_clause(user_output, chars(Cs)),
    false.
