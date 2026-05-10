:- library("dcg").
:- library("list").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4 Lexical elements
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_whitespace(Cs) --> token_eager(token_whitespace_, Cs).

term_expansion(token_whitespace_) -->
    findall((token_whitespace_(C) --> [C]), list_element("\t\n\v\f\r ", C)).

token_whitespace_.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.1 Keywords
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(token_keyword) -->
    findall(
        (token_keyword(Cs) --> Cs),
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

token_keyword.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.2 Identifiers
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_identifier([C|Cs]) -->
    token_nondigit(C), token_eager(token_identifier_, Cs).

token_identifier_(C) --> token_nondigit(C).
token_identifier_(C) --> token_digit(C).

term_expansion(token_nondigit) -->
    findall(
        (token_nondigit(C) --> [C]),
        (   list_element(
                "_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", C
            )
        )
    ).

token_nondigit.

% universal-character-name
term_expansion(token_digit) -->
    findall((token_digit(C) --> [C]), list_element("0123456789", C)).

token_digit.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.3 Universal character names
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.4 Constants
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% token_constant([C|Cs]) -->
%     token_eager(token_digit, [C|Cs]).
% token_constant(Cs) -->
%     "'", token_lazy(token_any, [C0|Cs0]), "'",
%     { list_map(dif(''''), [C0|Cs0]), list_append(["'",[C0|Cs0],"'"], Cs) }.


    % 6.4.4.1 Integer constants

term_expansion(token_octal_digit) -->
    findall((token_octal_digit(C) --> [C]), list_element("01234567", C)).

token_octal_digit.

term_expansion(token_hexadecimal_digit) -->
    findall(
        (token_hexadecimal_digit(C) --> [C]),
        list_element("0123456789abcdefABCDEF", C)
    ).

token_hexadecimal_digit.


    % 6.4.4.4 Character constants

token_character(Cs) -->
    "'", token_character_(Cs), "'".

token_character_([]) --> [].
token_character_([C|Cs]) --> "\\", !, token_escape(C), token_character_(Cs).
token_character_([C|Cs]) --> [C], { @\=(C, '\n') }, token_character_(Cs).

token_escape(C) --> token_simple_escape(C).
token_escape(C) --> token_octal_escape(C).
token_escape(C) --> token_hexadecimal_escape(C).

token_simple_escape('''') --> "'".
token_simple_escape('"') --> """".
token_simple_escape('?') --> "?".
token_simple_escape('\\') --> "\\".
token_simple_escape('\a') --> "a".
token_simple_escape('\b') --> "b".
token_simple_escape('\f') --> "f".
token_simple_escape('\n') --> "n".
token_simple_escape('\r') --> "r".
token_simple_escape('\t') --> "t".
token_simple_escape('\v') --> "v".

token_octal_escape(C) -->
    token_octal_digit(C0), token_octal_digit(C1), token_octal_digit(C2), !,
    { number_chars(Code, [C0,C1,C2]), char_code(C, Code) }.
token_octal_escape(C) -->
    token_octal_digit(C0), token_octal_digit(C1), !,
    { number_chars(Code, [C0,C1]), char_code(C, Code) }.
token_octal_escape(C) -->
    token_octal_digit(C0), !,
    { number_chars(Code, [C0]), char_code(C, Code) }.

token_hexadecimal_escape(C) -->
    "x", token_eager(token_hexadecimal_digit, [C0|Cs0]),
    { number_chars(Code, ['0','x',C0|Cs0]), char_code(C, Code) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.5 String literals
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_string(Cs) -->
    """", token_string_(Cs), """".

token_string_([]) --> [].
token_string_([C|Cs]) --> "\\", !, token_escape(C), token_string_(Cs).
token_string_([C|Cs]) --> [C], { @\=(C, '\n') }, token_string_(Cs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.6 Punctuators
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(token_punctuator) -->
    findall(
        (token_punctuator(Cs) --> Cs),
        (   list_element([
                ["%:%:"],
                ["<<=",">>=","..."],
                [ "##", "->", "++", "--", "<<", ">>"],
                [ "<=", ">=", "==", "!=", "&&", "||"],
                [ "*=", "/=", "%=", "+=", "-=", "&=", "^=", "|="],
                [ "<:", ":>", "<%", "%>", "%:"],
                [  "[",  "]",  "(",  ")",  "{",  "}",  "<",  ">"],
                [  ".",  "&",  "*",  "+",  "-",  "~",  "!",  "?"],
                [  ":",  ";",  ",",  "#",  "/",  "%",  "^",  "|",  "="]
            ], Css),
            list_element(Css, Cs)
        )
    ).

token_punctuator.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.7 Header names
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_header(h([C|Cs])) -->
    "<", token_header_('>', [C|Cs]), ">".

token_header_(_, []) --> [].
token_header_(B, [C|Cs]) -->
    [C], { list_map(@\=(C), [B,'\n']) }, token_header_(B, Cs).

% token_header(q([C|Cs])) -->
%     """", token_lazy(token_any, [C|Cs]), """",
%     {   list_map(dif('"'), [C|Cs]),
%         list_map(dif('\n'), [C|Cs])
%     }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.8 Preprocessing numbers
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_number(['.',C|Cs]) --> ".", token_digit(C), token_numbers_(Cs).
token_number([C|Cs]) --> token_digit(C), token_numbers_(Cs).

token_numbers_([C|Cs]) -->
    token_digit(C), token_numbers_(Cs).
token_numbers_([C|Cs]) -->
    token_nondigit(C), token_numbers_(Cs).
token_numbers_([C0,C1|Cs]) -->
    [C0,C1],
    { list_element("+-", C1) },
    { list_element("eEpP", C0) },
    token_numbers_(Cs).
token_numbers_(['.'|Cs]) -->
    ".", token_numbers_(Cs).
token_numbers_([]) --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    6.4.9 Comments
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_comment(block(Cs)) -->
    "/*", token_lazy(token_any, Cs), "*/",
    { \+ (list_append(_, [C0,C|_], Cs), \+ @\=([C0,C], "*/")) }.
token_comment(line(Cs)), "\n" -->
    "//", token_lazy(token_any, Cs), "\n",
    { list_map(@\=('\n'), Cs) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Consumer
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_eager(G__1, [C|Cs]) --> call(G__1, C), token_eager(G__1, Cs).
token_eager(_G__1, []) --> [].

token_lazy(_G__1, []) --> [].
token_lazy(G__1, [C|Cs]) --> call(G__1, C), token_lazy(G__1, Cs).

token_any(C) --> [C].
