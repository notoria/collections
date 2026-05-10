:- include(term_chars).
:- set_prolog_flag(double_quotes, chars).
:- use_module(library(lists), [append/2]).
:- use_module(library(between)).
:- op(   0,  fx, [ mode, public, dynamic, volatile, discontiguous,
                   multifile, block, meta_predicate,
                   initialization ]).
:- op(   0, xfy, [ do ]).
:- op(   0,  fy, [ spy, nospy ]).
% :- op(   0, xfy, [ : ]).
:- op(   0, yfx, [ \ ]).
% :- op(   0,  fy, [ + ]).

charset :-
    % countall('@charset'(_), N),
    findall(C, '@charset'(C), Cs),
    length(Cs, N),
    portray_clause(user_error, size(N)), flush_output(user_error),
    portray_clause(user_output, charset(Cs)),
    false.

'@charset'(Ch) :-
    Os = [quoted(true)],
    length(Cs0, 6),
    phrase('@@charset', Cs0),
    append(["'\\x",Cs0,"\\'."], Cs1),
    catch(term_from_chars(Ch, [], Cs1, _), error(syntax_error(_),_), false),
    term_to_chars(Ch, Os, Cs, []),
    \+ append("'\\x", _, Cs).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

'@@charset' --> { length(Cs, 5) }, "0", map('@@charset', Cs).
'@@charset' --> { length(Cs, 4) }, "10", map('@@charset', Cs).

'@@charset'(C) --> [C], { member(C, "0123456789abcdef") }.
