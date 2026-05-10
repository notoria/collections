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

succ(S0, S) :-
    var(S0),
    var(S),
    throw(error(instantiation_error,succ/2)).
succ(S0, S) :-
    integer(S0), !,
    S0 @>= 0,
    S is S0+1.
succ(S0, S) :-
    integer(S), !,
    S0 is S-1.

% charset("\n!""%'()*+,-./01;Z[\\]_`n{|}").
charset("\n!""%'()*+,-./01;Z[\\]n{|}").

element(_Gs) --> [].
element(Gs) --> { member(G, Gs) }, call(G).

tokens(S0) -->
    element([letter(S0),digit(S0),grphc(S0),solo(S0),layout(S0),meta(S0)]).
    % ([] | letter | digit | grphc | solo | layout | meta).

letter(S0) -->
    { succ(S, S0) },
    [C], { member(C, "n") },
    element([grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | grphc | solo | layout | meta).
digit(S0) -->
    { succ(S, S0) },
    [C], { member(C, "01") },
    element([letter(S),grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | grphc | solo | layout | meta).
grphc(S0) -->
    { succ(S, S0) },
    [C], { member(C, "-\\.") },
    element([letter(S),digit(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | digit | solo | layout | meta).
solo(S0) -->
    { succ(S, S0) },
    % [C], { member(C, "!,;|%") },
    [C], { member(C, "!,;|") },
    element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | digit | grphc | solo | layout | meta).
solo(S0) -->
    { succ(S1, S0), succ(S, S1) },
    "(", element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]), ")".
solo(S0) -->
    { succ(S1, S0), succ(S, S1) },
    "[", element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]), "]".
solo(S0) -->
    { succ(S1, S0), succ(S, S1) },
    "{", element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]), "}".
layout(S0) -->
    { succ(S, S0) },
    "\n",
    element([letter(S),digit(S),grphc(S),solo(S),meta(S)]).
    % ([] | letter | digit | grphc | solo | meta).
meta(S0) -->
    { succ(S, S0) },
    [C], { member(C, "'""") },
    element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | digit | grphc | solo | layout | meta).

element(Es, E) :-
    member(E, Es).

variant(T, U) :-
    subsumes_term(T, U),
    subsumes_term(U, T).

test :-
    test(_).

test(N1) :-
    length(Cs1, N1),
    call_nth(phrase(tokens(N1), Cs1), Nth),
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
    portray_clause(user_output, N1-Nth), flush_output,
    false.
