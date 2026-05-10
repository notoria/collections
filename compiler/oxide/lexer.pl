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

token_(T) --> token_eager(token_layout, _), !, token(T).

token(token(keyword,Cs))    --> lexer_keyword(Cs), !.
token(token(identifier,Cs)) --> lexer_identifier(Cs), !.
token(token(number,N))      --> lexer_number(N), !.
token(token(graphic,Cs))    --> lexer_graphic(Cs), !.

token_layout(comment(Cs)) --> "//", !, token_lazy(token_any, Cs), "\n".
token_layout(whitespace) --> token_eager(lexer_whitespace, [_|_]).

lexer_whitespace(' ') --> " ".
lexer_whitespace('\n') --> "\n".
lexer_whitespace('\t') --> "\t".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Keyword
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(lexer_keyword, (lexer_keyword(Cs) --> Cs)) :-
    list_element([
        ["fn","return"],
        ["break","continue","loop"],
        % ["if","else"],
        ["match"],
        ["let","mut","shrd","uniq"]
    ], Css),
    list_element(Css, Cs).

lexer_keyword.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Identifier
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lexer_identifier([C|Cs]) -->
    lexer_letter(C), token_eager(lexer_letter_digit, Cs).

lexer_letter_digit(C) --> lexer_letter(C).
lexer_letter_digit(C) --> lexer_digit(C).

term_expansion(lexer_letter, (lexer_letter(C) --> [C])) :-
    list_element("_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", C).

lexer_letter.

term_expansion(lexer_digit, (lexer_digit(C) --> [C])) :-
    list_element("0123456789", C).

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

term_expansion(lexer_graphic, (lexer_graphic(Cs) --> Cs)) :-
    list_element([
        ["==","!=","<=",">=","=>"],
        ["=","<",">","+","-","*","/","&","'",",",":",";","{","}","(",")"]
    ], Css),
    list_element(Css, Cs).

lexer_graphic.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

token_lazy(_G__1, []) --> [].
token_lazy(G__1, [E|Es]) --> call(G__1, E), token_lazy(G__1, Es).

token_eager(_G__1, [E|Es]) --> call(G__1, E), token_eager(G__1, Es).
token_eager(G__1, []) --> [].

token_any(E) --> [E].
