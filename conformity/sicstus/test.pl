:- set_prolog_flag(double_quotes, chars).
:- op(   0,  fx, [ mode, public, dynamic, volatile, discontiguous,
                   multifile, block, meta_predicate,
                   initialization ]).
:- op(   0, xfy, [ do ]).
:- op(   0,  fy, [ spy, nospy ]).
% :- op(   0, xfy, [ : ]).
:- op(   0, yfx, [ \ ]).
% :- op(   0,  fy, [ + ]).

:- include(term_chars).
:- include(basic).
