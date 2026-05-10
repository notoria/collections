:- library("dcg").
:- library("pio").
:- library("list").
:- library("format").

%:- use_module(library(dcgs)).
%:- use_module(library(pio)).

lines([]) --> [].
lines([Line|Lines]) -->
    line(Line),
    { dif(Line, "") },
    % ("\n" ; call(eos)), % Create choice when writing.
    "\n",
    lines(Lines).

eos([], []).

line([]) --> [].
line([L|Ls]) --> [L], { dif(L, '\n') }, line(Ls).


read :-
    phrase_from_file(lines(Lines), [], "readme"),
    portray_clause(user_error, Lines).

write :-
    Lines = ["Hello world","This is Prolog"],
    portray_clause(user_error, Lines),
    phrase_to_file(lines(Lines), [], "/tmp/readme").
