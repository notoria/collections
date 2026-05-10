:- set_prolog_flag(double_quotes, chars).
:- use_module(library(dcgs)).
:- use_module(library(iso_ext), [call_nth/2]).
:- use_module(library(lists), [append/3,length/2,maplist/2,member/2]).
:- use_module(library(format), [portray_clause/2]).

% charset("\n!""%'()*+,-./01;Z[\\]_`n{|}").
charset("\n!""%'()*+,-./01;Z[\\]n{|}").

element(Es, E) :-
    member(E, Es).

test :-
    test(_).

test(N1) :-
    charset(Cs0),
    length(Cs0, N0),
    portray_clause(user_error, length(N0)),
    length(Cs1, N1),
    call_nth(maplist(element(Cs0), Cs1), Nth),
    % Cs = Cs1,
    % append(_, ".", Cs1), Cs = Cs1,
    append(Cs1, "\n.", Cs),
    catch(term_from_chars(_, [], Cs, _), error(syntax_error(_),_), false),
    % \+ append(_, ".", Cs),
    portray_clause(user_output, N1-Nth),
    false.
