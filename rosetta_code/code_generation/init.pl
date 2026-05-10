:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

:- use_module(lexer).
:- use_module(parser).
:- use_module(cg).
:- use_module(vm).
% :- use_module(interpreter).

test :-
    (   '$toplevel':argv([Cs|_]),
        atom_chars(File, Cs)
    ;   File = 'test.t'
    ),

    % Lexer.
    phrase_from_file(lexer:seq(Text), File),
    lexer:tokens(Text, [_|RevTs]),
    reverse(RevTs, Ts0),
    maplist(extract_token, Ts0, Ts),
    *format("Tokens: ~q\n", [Ts]),

    % Parser.
    parser:parse(Ts, Ast),
    *format("AST: ~q\n", [Ast]),

    % Get all the strings.
    cg:tree_walker(user:take_str, Ast, [], Ss0),
    dedup(Ss0, Ss),

    % Get all the identifiers.
    cg:tree_walker(user:take_id, Ast, [], Ids0),
    dedup(Ids0, Ids),

    % Generate bytecode.
    cg:compile(Ast, Code0, Ids, Ss),
    append(Code0, [halt], Code),
    *format("Instructions: ~q\n", [Code]),

    % Prepare the virtual machine.
    same_length(Ids, Stack),
    maplist(=(0), Stack),
    S0 = s(Code, Code, Stack, Ss),

    % Run the virtual machine.
    phrase(vm:run, [S0], [S]),
    *format("Final state: ~q\n", [S]).

extract_token(token(_, _, T), T).

test_walker :-
    (   argv([Cs|_]),
        atom_chars(File, Cs)
    ;   File = 'test.t'
    ),
    phrase_from_file(lexer:seq(Text), File),
    lexer:tokens(Text, [_|RevTs]),
    reverse(RevTs, Ts0),
    maplist(extract_token, Ts0, Ts),
    format("Tokens: ~q\n", [Ts]),
    parser:parse(Ts, Ast),
    format("AST: ~q\n", [Ast]),
    cg:tree_walker(take_id, Ast, [], Ls0),
    dedup(Ls0, Ls),
    format("Result: ~q\n", [Ls]).

take_str(str(S), [S]).
take_id(id(Id) = _, [Id]).

dedup(Ls0, Ls) :-
    reverse(Ls0, RevLs0),
    dedup_(RevLs0, RevLs),
    reverse(RevLs, Ls).

dedup_([], []).
dedup_([L|Ls], Ms) :-
    (   member(L, Ls) ->
        Ms0 = Ms
    ;   Ms = [L|Ms0]
    ),
    dedup_(Ls, Ms0).
