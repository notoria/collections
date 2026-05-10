:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(charsio)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

:- use_module(scm).

subterms_from_file(File, T0) :-
    phrase_from_file(seq(Cs0), File),
    phrase((seq(Cs), "\n"), Cs0),
    phrase(scm:func(T), Cs), !,
    scm:subterms(T0, T).
