:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

:- use_module(lexer).
:- use_module(parser).

test_lexer :-
    % File = 'prime.t',
    % File = 'while.t',
    % File = 'ascii_mandlebrot.t',
    File = 'fizzbuzz.t',
    phrase_from_file(lexer:seq(Text), File),
    lexer:tokens(Text, RevTs),
    reverse(RevTs, Ts),
    maplist(output, Ts), nl,
    false.
test_lexer.

output(token(Line, Col, Id)) :-
    write(Line), write(' '),
    write(Col), write(' '),
    Id =.. [N0|Args],
    lexer:printer(N0, N),
    write(N),
    (   N \= 'Identifier', Args = [A] ->
        write(' '), write(A)
    ;   N = 'Identifier', Args = [A] ->
        write(' '), maplist(write, A)
    ;   true
    ),
    nl.

test :-
    argv([A|_]),
    atom_chars(File, A),
    % File = 'bottles.t',
    % File = 'deep.t',
    % File = 'fib.t',
    % File = 'gcd.t',
    % File = 'neg.t',
    % File = 'count.t',
    % File = 'fac.t',
    % File = 'fizzbuzz.t',
    % File = 'ascii_mandlebrot.t',
    % File = 'prime.t',
    phrase_from_file(lexer:seq(Text), File),
    *Text = "a=11;;\nb=22;\nc=33;",
    lexer:tokens(Text, [_|RevTs]),
    reverse(RevTs, Ts0),
    % maplist(output, Ts), nl,
    maplist(extract_token, Ts0, Ts),
    % maplist(writeln, Ts),
    maplist(write, Ts), nl,
    *parser:parse([id("count"),=,int(1),;], Ast),
    *parser:parse([id("count"),=,int(1),-,int(2),;], Ast),
    *parser:parse([id("count"),=,int(1),-,-,int(2),;], Ast),
    *parser:parse([id("count"),=,int(1),*,int(2),*,int(3),;], Ast),
    *parser:parse([id("count"),=,int(1),+,int(2),+,int(3),;], Ast),
    *parser:parse([id("a"),=,-,int(11),*,int(11),;], Ast),
    *parser:parse([id("a"),=,id("b"),and,id("c"),;], Ast),
    *parser:parse([if,'(',id("a"),')','{',id("b"),=,id("c"),;,'}'], Ast),
    *parser:parse([id("a"),=,int(11),;,id("b"),=,int(22),;,id("c"),=,int(33),;], Ast),
    *parser:parse([while,'(','(',id("k"),*,id("k"),=<,id("n"),')',and,'(',id("p"),')',')','{',id("p"),=,id("n"),/,id("k"),*,id("k"),dif,id("n"),;,id("k"),=,id("k"),+,int(2),;,'}'], Ast),
    *parser:parse([if,'(',id("p"),')','{',print,'(',id("n"),',',str(" is prime\\n"),')',;,id("count"),=,id("count"),+,int(1),;,'}'], Ast),
    format("Tokens: ~q\n", [Ts]),
    % parser:parse([if,'(',not,'(',id("i"),mod,int(15),')',')',print,'(',str("FizzBuzz"),')',;,else,if,'(',not,'(',id("i"),mod,int(3),')',')',print,'(',str("Fizz"),')',;,else,if,'(',not,'(',id("i"),mod,int(5),')',')',print,'(',str("Buzz"),')',;,else,print,'(',id("i"),')',;,print,'(',str("\\n"),')',;], Ast),
    *parser:parse([if,'(',not,'(',id("i"),mod,int(5),')',')',print,'(',str("Buzz"),')',;,else,print,'(',id("i"),')',;,print,'(',str("\\n"),')',;], Ast),
    catch(parser:parse(Ts, Ast), E, (write(E), nl, false)),
    format("AST: ~q\n", [Ast]),
    parser_printer(Ast),
    false.
test.

writeln(X) :-
    write(X), nl.

extract_token(token(_, _, T), T).

parser_printer(Ast) :-
    (   functor(Ast, _, 0) ->
        (   Ast = (;) ->
            write(Ast), nl
        ;   true
        )
    ;   Ast =.. [F, A], parser:printer(Ast, Name) ->
        write(Name), write(' '),
        (   F \= str, maplist(write, A) ->
            true
        ;   write(A)
        ), nl
    ;   Ast =.. [F, L, R],
        parser:printer(Ast, Name),
        write(Name), nl,
        parser_printer(L), !, % Why?
        parser_printer(R),
        true
    ;   true
    ).
