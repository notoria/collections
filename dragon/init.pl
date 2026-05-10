:- use_module(library(debug)).
:- use_module(library(iso_ext)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(time)).
:- use_module(dragon2).
:- use_module(render).

do :-
    dragon(Ds),
    Ds = [_|_],
    length(Ds, N),
    (   N > 2^13, halt
    ;   true
    ),
    phrase(render(Ds), Cs),
    format(user_output, "~s\n", [Cs]),
    flush_output(user_output),
    sleep(2),
    false.
do.

% scryer-prolog -g do -t halt

