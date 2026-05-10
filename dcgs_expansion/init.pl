:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(reif)).
:- use_module(library(pio)).
:- use_module(dcg_compiler).
:- use_module(dst).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

compile :-
    File = '/home/begin/Templates/rust/scryer/scryer-prolog/future_toplevel.pl',
    % File = '/tmp/printer.pl',
    % File = '/tmp/dcgs_printer.pl',
    % File = 'dcg_compiler.pl',
    phrase_from_file(seq(Cs0), File),
    phrase(dcgc:clauses(Cls0), Cs0),
    tfilter(dcgc:is_dcg, Cls0, Cls1),
    maplist(dcgc:dcg_compiler, Cls1, Cls),
    maplist(portray_clause, Cls).

:- use_module(library(charsio)).

test :-
    File = 'dcg_compiler.pl',
    phrase_from_file(seq(Cs0), File), % With `$`, index is out of bound (Heap).
    phrase(dst:clauses(Cls0), Cs0),
    tfilter(dcgc:is_dcg, Cls0, Cls1),
    maplist(dcgc:dcg_compiler, Cls1, Cls),
    maplist(portray_clause, Cls).

% ordines init -g compile -t halt > dst.pl
