:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

:- use_module(lexer).
:- use_module(parser).
:- use_module(tree_walk).

test :-
    (   argv([Cs|_]),
        atom_chars(File, Cs)
    ;   File = 'hello.t'
    ),
    phrase_from_file(lexer:seq(Text), File),
    lexer:tokens(Text, [_|RevTs]),
    reverse(RevTs, Ts0),
    maplist(extract_token, Ts0, Ts),
    format("Tokens: ~q\n", [Ts]),
    parser:parse(Ts, Ast),
    format("AST: ~q\n", [Ast]),
    phrase(tree_walk:execute(Ast), [s([])], [s(Vs)]),
    *maplist(portray_clause, Vs).

extract_token(token(_, _, T), T).
