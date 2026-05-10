:- library("dcg").
:- library("list").
:- include("phase1").
:- include("phase2").
:- include("phase3").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tokenizer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

tokenizer(Cs, _Ts) :-
    \+ ground(Cs), !,
    throw(error(instantiation_error,tokenizer/2)).
tokenizer(Cs0, Ts) :-
    phrase(phase1(Cs0), Cs1),
    phrase(phase2(Cs1), Cs2),
    % phase3(Cs2, Ts).
    phrase(lexer_eager(token_skip, _), Cs2, Cs), !,
    % call_semidet(phrase(lexer_lazy(token, Ts), Cs)).
    phrase(lexer_lazy(token, Ts), Cs), !.

token(T) -->
    lexer_eager(token_skip, _), !,
    token_(T), !,
    lexer_eager(token_skip, _), !.

token_(token(keyword,Cs))    --> lexer_keyword(Cs).
token_(token(identifier,Cs)) --> lexer_identifier(Cs).
token_(token(constant,Cs))   --> lexer_constant(Cs).
token_(token(string,Cs))     --> lexer_string(Cs).
token_(token(punctuator,Cs)) --> lexer_punctuator(Cs).

token_skip(ws([C|Cs]))       --> lexer_eager(lexer_whitespace, [C|Cs]).
token_skip(comments([C|Cs])) --> lexer_eager(lexer_comment, [C|Cs]).

% lexer_whitespace(C) --> [C], { '$char_type'(C, whitespace) }.
% lexer_whitespace(C) --> [C], { list_element(" \n\t", C) }.
term_expansion(lexer_whitespace) -->
    findall((lexer_whitespace(C) --> [C]), list_element(" \n\t", C)).

lexer_whitespace.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4 Lexical elements
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.1 Keywords
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(lexer_keyword) -->
    findall(
        (lexer_keyword(Cs) --> Cs),
        (   list_element([
                [      "auto",    "break",          "case",         "char"],
                [     "const", "continue",       "default",           "do"],
                [    "double",     "else",          "enum",       "extern"],
                [     "float",      "for",          "goto",           "if"],
                [    "inline",      "int",          "long",     "register"],
                [  "restrict",   "return",         "short",       "signed"],
                [    "sizeof",   "static",        "struct",       "switch"],
                [   "typedef",    "union",      "unsigned",         "void"],
                [  "volatile",    "while",      "_Alignas",     "_Alignof"],
                [   "_Atomic",    "_Bool",      "_Complex",     "_Generic"],
                ["_Imaginary","_Noreturn","_Static_assert","_Thread_local"]
            ], Css),
            list_element(Css, Cs)
        )
    ).

lexer_keyword.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.2 Identifiers
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_identifier([C|Cs]) -->
    lexer_nondigit(C), lexer_eager(lexer_identifier_, Cs).

lexer_identifier_(C) --> lexer_nondigit(C).
lexer_identifier_(C) --> lexer_digit(C).

% TODO: Finish this.
% lexer_nondigit(C) -->
%     [C],
%     % { '$char_type'(C, alnum) }.
%     {   list_element(
%             "_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", C
%         )
%     }.
% universal-character-name

% lexer_digit(C) --> [C], { '$char_type'(C, decimal_digit) }.
% lexer_digit(C) --> [C], { list_element("0123456789", C) }.

term_expansion(lexer_nondigit) -->
    findall(
        (lexer_nondigit(C) --> [C]),
        (   list_element(
                "_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", C
            )
        )
    ).

lexer_nondigit.

term_expansion(lexer_digit) -->
    findall((lexer_digit(C) --> [C]), list_element("0123456789", C)).

lexer_digit.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.3 Universal character names
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.4 Constants
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_constant([C|Cs]) -->
    lexer_eager(lexer_digit, [C|Cs]).
lexer_constant(Cs) -->
    "'", lexer_lazy(lexer_any, [C0|Cs0]), "'",
    { list_map(dif(''''), [C0|Cs0]), list_append(["'",[C0|Cs0],"'"], Cs) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.5 String literals
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_string(Cs) -->
    """", lexer_lazy(lexer_any, Cs), """",
    { list_map(dif('"'), Cs) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.6 Punctuators
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(lexer_punctuator) -->
    findall(
        (lexer_punctuator(Cs) --> Cs),
        (   list_element([
                [  "[",  "]",  "(",  ")",  "{",  "}",  "<",  ">"],
                [  ".",  "&",  "*",  "+",  "-",  "~",  "!",  "?"],
                [  ":",  ";",  ",",  "#",  "/",  "%",  "^",  "|",  "="],
                [ "##", "->", "++", "--", "<<", ">>"],
                [ "<=", ">=", "==", "!=", "&&", "||"],
                [ "*=", "/=", "%=", "+=", "-=", "&=", "^=", "|="],
                ["<<=",">>=","..."],
                [ "<:", ":>", "<%", "%>", "%:","%:%:"]
            ], Css),
            list_element(Css, Cs)
        )
    ).

lexer_punctuator.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.7 Header names
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_header(h([C|Cs])) -->
    "<", lexer_lazy(lexer_any, [C|Cs]), ">",
    {   list_map(dif('>'), [C|Cs]),
        list_map(dif('\n'), [C|Cs])
    }.
lexer_header(q([C|Cs])) -->
    """", lexer_lazy(lexer_any, [C|Cs]), """",
    {   list_map(dif('"'), [C|Cs]),
        list_map(dif('\n'), [C|Cs])
    }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.8 Prepocessing numbers
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.9 Comments
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_comment(block(Cs)) -->
    "/*", lexer_lazy(lexer_any, Cs), "*/",
    { \+ (list_append(_, [C0,C|_], Cs), \+ dif([C0,C], "*/")) }.
lexer_comment(line(Cs)), "\n" -->
    "//", lexer_lazy(lexer_any, Cs), "\n",
    { list_map(dif('\n'), Cs) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Consumer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_eager(G__1, [C|Cs]) --> call(G__1, C), lexer_eager(G__1, Cs).
lexer_eager(_G__1, []) --> [].

lexer_lazy(_G__1, []) --> [].
lexer_lazy(G__1, [C|Cs]) --> call(G__1, C), lexer_lazy(G__1, Cs).

lexer_any(C) --> [C].
