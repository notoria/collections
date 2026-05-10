:- set_prolog_flag(double_quotes, chars).
:- use_module(library(dcgs)).
:- use_module(library(iso_ext), [call_nth/2,succ/2]).
:- use_module(library(lists), [append/3,length/2,maplist/2,member/2]).
:- use_module(library(format), [portray_clause/2]).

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
    portray_clause(user_output, N1-Nth),
    portray_clause(user_output, Cs-Ds),
    false.
