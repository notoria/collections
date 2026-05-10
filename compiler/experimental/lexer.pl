:- library("dcg").
:- library("list").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Token
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

tokens(Cs, Ts) :-
    \+ ground(Cs), !,
    throw(error(instantiation_error,tokens/2)).
tokens(Cs, Ts) :-
    phrase((token_eager(token_, Ts),token_eager(token_layout, _)), Cs), !.

token_(T) --> token_layout(_), !, token(T).

token(keyword(Cs))    --> lexer_keyword(Cs), !.
token(identifier(Cs)) --> lexer_identifier(Cs), !.
token(number(N))      --> lexer_number(N), !.
token(graphic(Cs))    --> lexer_graphic(Cs), !.

token_layout(comment(Cs)) --> "//", !, token_lazy(token_any, Cs), "\n".
token_layout(whitespace) --> token_eager(lexer_whitespace, [_|_]).

term_expansion(lexer_whitespace) -->
    findall((lexer_whitespace(C) --> [C]), list_element(" \n\t", C)).

lexer_whitespace.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Keyword
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(lexer_keyword) -->
    findall(
        (lexer_keyword(Cs) --> Cs),
        list_element(["if","else","fn","return","while"], Cs)
    ).

lexer_keyword.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Identifier
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_identifier([C|Cs]) -->
    lexer_letter(C), token_eager(lexer_letter_digit, Cs).

lexer_letter_digit(C) --> lexer_letter(C).
lexer_letter_digit(C) --> lexer_digit(C).

term_expansion(lexer_letter) -->
    findall(
        (lexer_letter(C) --> [C]),
        (   list_element(
                "_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", C
            )
        )
    ).

lexer_letter.

term_expansion(lexer_digit) -->
    findall((lexer_digit(C) --> [C]), list_element("0123456789", C)).

lexer_digit.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Number
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_number(N) -->
    token_eager(lexer_digit, [C|Cs]), !,
    { number_chars(N, [C|Cs]) }.
lexer_number(N) -->
    "'", lexer_letter_digit(C), "'",
    { char_code(C, N) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graphic
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(lexer_graphic) -->
    findall(
        (lexer_graphic(Cs) --> Cs),
        (   list_element([
                ["==","!=","<=",">="],
                ["=","<",">","+","-","*","/",";","{","}","(",")"]
            ], Css),
            list_element(Css, Cs)
        )
    ).

lexer_graphic.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_lazy(G__1, []) --> [].
token_lazy(G__1, [E|Es]) --> call(G__1, E), token_lazy(G__1, Es).

token_eager(G__1, [E|Es]) --> call(G__1, E), token_eager(G__1, Es).
token_eager(G__1, []) --> [].

token_any(E) --> [E].
