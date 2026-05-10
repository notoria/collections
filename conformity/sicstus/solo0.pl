:- include(term_chars).
:- set_prolog_flag(double_quotes, chars).
:- use_module(library(lists), [maplist/2]).
:- op(   0,  fx, [ mode, public, dynamic, volatile, discontiguous,
                   multifile, block, meta_predicate,
                   initialization ]).
:- op(   0, xfy, [ do ]).
:- op(   0,  fy, [ spy, nospy ]).
% :- op(   0, xfy, [ : ]).
:- op(   0, yfx, [ \ ]).
% :- op(   0,  fy, [ + ]).

% charset("\n!""%'()*+,-./01;Z[\\]_`n{|}").
charset("\n!""%'()*+,-./01;Z[\\]n{|}").

element(Es, E) :-
    member(E, Es).

variant(T, U) :-
    subsumes_term(T, U),
    subsumes_term(U, T).

test :-
    test(_).

test(N1) :-
    charset(Cs0),
    length(Cs0, N0),
    portray_clause(user_error, length(N0)),
    length(Cs1, N1),
    call_nth(maplist(element(Cs0), Cs1), Nth),
    append(Cs1, "\n.", Cs),
    catch(term_from_chars(T, [], Cs, _), error(syntax_error(_),_), false),
    Os = [quoted(true),ignore_ops(false)],
    (   term_to_chars(T, Os, Ds, "\n.")
    ->  true
    ;   portray_clause(user_output, N1*Nth),
        false
    ),
    (   catch(term_from_chars(U, [], Ds, _), error(syntax_error(_),_), true)
    ->  true
    ;   portray_clause(user_output, N1+Nth),
        false
    ),
    \+ variant(T, U),
    portray_clause(user_output, N1-Nth),
    false.
