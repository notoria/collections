:- use_module(library(dcgs)).
:- use_module(library(pio)).

eos([], []).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).
% seq([S|Ss]) --> [S], (call(eos) | seq(Ss)), !. % Not good.
% seq([S|Ss]) --> [S], (call(eos) ; seq(Ss)), !. % Not good.

lines([]) --> call(eos), !.
lines([Line|Lines]) --> line(Line), lines(Lines).

line([]) --> ("\n"; call(eos)), !.
line([L|Ls]) --> [L], line(Ls).
