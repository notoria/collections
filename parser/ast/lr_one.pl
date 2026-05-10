:- module(lr_one, []).

% TODO: Polish this tool.

:- use_module(library(debug)).
:- use_module(library(charsio), [char_type/2, read_term_from_chars/2]).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(lists)).
:- use_module(library(reif)).


state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

% seq([]) --> [].
% seq([S|Ss]) --> [S], seq(Ss).

end_with_period(".") --> ['.', C], { \+ char_type(C, graphic_token) }.
end_with_period([S|Ss]) --> [S], end_with_period(Ss).
end_with_period(".") --> ".".

% Greedy.
ws --> [S], { member(S, " \n\t") }, !, ws.
ws --> [].

% Greedy.
skip_comment --> "%", ..., "\n", !, ws, skip_comment.
skip_comment --> "/*", ..., "*/", !, ws, skip_comment.
skip_comment --> "".

... --> [].
... --> [_], ... .

:- use_module(library(format)).
:- use_module(library(lists)).

skip --> ws, skip_comment, ws.

ast([]) --> [].
ast([Cl|Cls]) --> end_with_period(Ss),
    {   catch(read_term_from_chars(Ss, Cl), E, false),
        (   nonvar(E) ->
            write([E, Ss]), nl,
            writeq(Ss), nl,
            false
        ;   true
        ),
        (   functor(Cl, (:-), 1) ->
            Cl =.. [_, F],
            (   functor(F, op, 3) ->
                call(F)
            ;   functor(F, use_module, 1) ->
                call(F)
            ;   true
            )
        ;   true
        )
    },
    skip, !,
    ast(Cls).
