:- library("dcg").
:- library("list").


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

eos([], []).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Consumer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

lookahead([]) --> [].
lookahead([C|Cs]), [C] --> [C], lookahead(Cs).
% lookahead(C), [C] --> [C].

unshift(C), [C] --> [].

token(_, Cs0, _) :-
    \+ ground(Cs0),
    throw(error(instantiation_error,token/3)).
token(T, Cs0, Cs) :-
    phrase('@token'(T), Cs0, Cs).

'@token'(T) -->
    lookahead([C]), { layout_char(C) }, !, layout_text(T). % layout token
'@token'(T) -->
    lookahead([C]), { end_line_comment_char(C) }, !, line_comment(T). % comment token
'@token'(T) -->
    lookahead([C]), { underscore_char(C) }, !, variable_token0(T). % variable token
'@token'(T) -->
    lookahead([C]), { capital_letter_char(C) }, !, variable_token1(T). % variable token
'@token'(T) -->
    lookahead([C]), { decimal_digit_char(C) }, !, number_token(T). % number token
'@token'(T) -->
    lookahead([C]), { small_letter_char(C) }, !, name_token(T). % name token
'@token'(T) -->
    lookahead([C]), { graphic_char(C) }, !, graphic_token(T). % graphic token
'@token'(T) -->
    lookahead([C]), { single_quote_char(C) }, !, squoted_token(T). % quoted token
'@token'(T) -->
    lookahead([C]), { solo_char(C) }, !, solo_token(T). % solo token.
'@token'(T) -->
    lookahead([C]), { double_quote_char(C) }, !, dquoted_token(T). % double quoted list
'@token'(T) -->
    lookahead([C]), { punctuation_char(C) }, !, punctuation_token(T). % punctuation
% token(T) -->
%     lookahead([C]), { open_char(C) }, !, open_token(T).
% token(T) -->
%     lookahead([C]), { close_char(C) }, !, close_token(T).
% token(T) -->
%     lookahead([C]), { open_list_char(C) }, !, open_list_token(T).
% token(T) -->
%     lookahead([C]), { close_list_char(C) }, !, close_list_token(T).
% token(T) -->
%     lookahead([C]), { open_curly_char(C) }, !, open_curly_token(T).
% token(T) -->
%     lookahead([C]), { close_curly_char(C) }, !, close_curly_token(T).
% token(T) -->
%     lookahead([C]), { bar_char(C) }, !, bar_token(T).
% token(T) -->
%     lookahead([C]), { comma_char(C) }, !, comma_token(T).


layout_text(layout([C|Cs])) --> [C], { layout_char(C) }, '@layout_text'(Cs).

'@layout_text'([]) --> eos.
'@layout_text'([]), [C] --> [C], { \+ layout_char(C) }.
'@layout_text'([C|Cs]) --> [C], { layout_char(C) }, '@layout_text'(Cs).

line_comment(line_comment([C|Cs])) -->
    [C], { end_line_comment_char(C) }, '@line_comment'(Cs).

'@line_comment'([]) --> eos.
'@line_comment'([C]) --> [C], { new_line_char(C) }.
'@line_comment'([C|Cs]) --> [C], { \+ new_line_char(C) }, '@line_comment'(Cs).


variable_token0(variable([C|Cs])) -->
    [C], { underscore_char(C) }, '@ulit_token'(Cs).

variable_token1(variable([C|Cs])) -->
    [C], { capital_letter_char(C) }, '@ulit_token'(Cs).


name_token(name([C|Cs])) --> [C], { small_letter_char(C) }, '@ulit_token'(Cs).

'@ulit_token'([]) --> eos.
'@ulit_token'([]), [C] --> [C], { \+ ulit_char(C) }.
'@ulit_token'([C|Cs]) --> [C], { ulit_char(C) }, '@ulit_token'(Cs).


solo_token(solo([C])) --> [C], { solo_char(C) }.


graphic_token(T) --> end_token(T), !.
graphic_token(T) --> lookahead("/*"), !, block_comment(T).
graphic_token(name([C|Cs])) --> [C], { graphic_char(C) }, '@graphic_token'(Cs).

'@graphic_token'([]) --> eos.
'@graphic_token'([]), [C] --> [C], { \+ graphic_char(C) }.
'@graphic_token'([C|Cs]) --> [C], { graphic_char(C) }, '@graphic_token'(Cs).

block_comment(block([/,*|Cs])) --> "/*", '@block_comment'(Cs).

'@block_comment'("*/") --> "*/", !.
'@block_comment'([C|Cs]) --> [C], '@block_comment'(Cs).


squoted_token(squoted([C|Cs])) -->
    [C], { single_quote_char(C) }, '@squoted_token'(Cs).

'@squoted_token'([C]) --> [C], { single_quote_char(C) }.
'@squoted_token'([C|Cs]) --> [C], { \+ single_quote_char(C) }, '@squoted_token'(Cs).


dquoted_token(dquoted([C|Cs])) -->
    [C], { double_quote_char(C) }, '@dquoted_token'(Cs).

'@dquoted_token'([C]) --> [C], { double_quote_char(C) }.
'@dquoted_token'([C|Cs]) --> [C], { \+ double_quote_char(C) }, '@dquoted_token'(Cs).


number_token(integer([C|Cs])) -->
    [C], { decimal_digit_char(C) }, '@integer_token'(Cs).

'@integer_token'([]) --> eos.
'@integer_token'([]), [C] --> [C], { \+ decimal_digit_char(C) }.
'@integer_token'([C|Cs]) --> [C], { decimal_digit_char(C) }, '@integer_token'(Cs).


punctuation_token(T) -->
    lookahead([C]), { open_char(C) }, !, open_token(T).
punctuation_token(T) -->
    lookahead([C]), { close_char(C) }, !, close_token(T).
punctuation_token(T) -->
    lookahead([C]), { open_list_char(C) }, !, open_list_token(T).
punctuation_token(T) -->
    lookahead([C]), { close_list_char(C) }, !, close_list_token(T).
punctuation_token(T) -->
    lookahead([C]), { open_curly_char(C) }, !, open_curly_token(T).
punctuation_token(T) -->
    lookahead([C]), { close_curly_char(C) }, !, close_curly_token(T).
punctuation_token(T) -->
    lookahead([C]), { bar_char(C) }, !, bar_token(T).
punctuation_token(T) -->
    lookahead([C]), { comma_char(C) }, !, comma_token(T).
punctuation_token(T) -->
    lookahead([C]), { end_line_comment_char(C) }, !, single_line_comment(T).

open_token(open) --> [C], { open_char(C) }.
close_token(close) --> [C], { close_char(C) }.
open_list_token(open_list) --> [C], { open_list_char(C) }.
close_list_token(close_list) --> [C], { close_list_char(C) }.
open_curly_token(open_curly) --> [C], { open_curly_char(C) }.
close_curly_token(close) --> [C], { close_curly_char(C) }.
bar_token(bar) --> [C], { bar_char(C) }.
comma_token(comma) --> [C], { comma_char(C) }.
single_line_comment(line([C|Cs])) -->
    [C], { end_line_comment_char(C) },
    '@single_line_comment'(Cs).

'@single_line_comment'("") --> eos.
'@single_line_comment'("\n") --> "\n".
'@single_line_comment'([C|Cs]) -->
    [C], { dif(C, '\n') },
    '@single_line_comment'(Cs).


end_token(end) -->
    [C], { end_char(C) }, eos.
end_token(end) -->
    [C], { end_char(C) }, lookahead([D]), { '@end_token'(D) }.
% end_token(end) -->
%     [C], { end_char(C) }, lookahead([D]), { layout_char(D) }.
% end_token(end) -->
%     [C], { end_char(C) }, lookahead([D]), { end_line_comment_char(D) }.

'@end_token'(C) :-
    layout_char(C).
'@end_token'(C) :-
    end_line_comment_char(C).

end_char('.').

% clause(N0, Ns, (H :- G)) :-
%     H =.. [N0,C],
%     list_element(Ns, N),
%     G =.. [N,C].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Other characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

other_char(_) :-
    false.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

backslash_char('\\').
single_quote_char('''').
double_quote_char('"').
back_quote_char('`').

term_expansion(meta_char) -->
    {   Gs = [
            backslash_char,single_quote_char,double_quote_char,back_quote_char
        ]
    },
    % findall(meta_char(C), (list_element(Gs, G), call(G, C))).
    findall((meta_char(C) :- G_0), (list_element(Gs, G_1), G_0 =.. [G_1,C])).

meta_char.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Layout characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

space_char(' ').
horizontal_tab_char('\t').
new_line_char('\n').

term_expansion(layout_char) -->
    { Gs = [space_char,horizontal_tab_char,new_line_char] },
    % findall(layout_char(C), (list_element(Gs, G), call(G, C))).
    findall((layout_char(C) :- G_0), (list_element(Gs, G_1), G_0 =.. [G_1,C])).

layout_char.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Punctuation characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

open_char('(').
close_char(')').
comma_char(',').
open_list_char('[').
close_list_char(']').
open_curly_char('{').
close_curly_char('}').
bar_char('|').
end_line_comment_char('%').

term_expansion(punctuation_char) -->
    {   Gs = [
            open_char,
            close_char,
            comma_char,
            open_list_char,
            close_list_char,
            open_curly_char,
            close_curly_char,
            bar_char,
            end_line_comment_char
        ]
    },
    % findall(punctuation_char(C), (list_element(Gs, G), call(G, C))).
    findall(
        (punctuation_char(C) :- G_0),
        (list_element(Gs, G_1), G_0 =.. [G_1,C])
    ).

punctuation_char.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Solo characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

cut_char('!').
semicolon_char(';').

term_expansion(solo_char) -->
    { Gs = [cut_char,semicolon_char] },
    % findall(solo_char(C), (list_element(Gs, G), call(G, C))).
    findall((solo_char(C) :- G_0), (list_element(Gs, G_1), G_0 =.. [G_1,C])).

solo_char.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graphic characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(graphic_quoted_char) -->
    { Cs = "#$&*+-./:<=>?@^~" },
    findall(graphic_quoted_char(C), list_element(Cs, C)).

graphic_quoted_char.

term_expansion(graphic_char) -->
    { Gs = [graphic_quoted_char,backslash_char] },
    % findall(graphic_char(C), (list_element(Gs, G), call(G, C))).
    findall((graphic_char(C) :- G_0), (list_element(Gs, G_1), G_0 =.. [G_1,C])).


graphic_char.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Alphanumeric characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(small_letter_char) -->
    { Cs = "abcdefghijklmnopqrstuvwxyz" },
    findall(small_letter_char(C), list_element(Cs, C)).
term_expansion(capital_letter_char) -->
    { Cs = "ABCDEFGHIJKLMNOPQRSTUVWXYZ" },
    findall(capital_letter_char(C), list_element(Cs, C)).
term_expansion(decimal_digit_char) -->
    { Cs = "0123456789" },
    findall(decimal_digit_char(C), list_element(Cs, C)).
term_expansion(binary_digit_char) -->
    { Cs = "01" },
    findall(binary_digit_char(C), list_element(Cs, C)).
term_expansion(octal_digit_char) -->
    { Cs = "01234567" },
    findall(octal_digit_char(C), list_element(Cs, C)).
term_expansion(hexadecimal_digit_char) -->
    { Cs = "0123456789AaBbCcDdEeFf" },
    findall(hexadecimal_digit_char(C), list_element(Cs, C)).

small_letter_char.
capital_letter_char.
decimal_digit_char.
binary_digit_char.
octal_digit_char.
hexadecimal_digit_char.
underscore_char('_').

term_expansion(letter_char) -->
    { Gs = [capital_letter_char,small_letter_char] },
    % findall(letter_char(C), (list_element(Gs, G), call(G, C))).
    findall((letter_char(C) :- G_0), (list_element(Gs, G_1), G_0 =.. [G_1,C])).

letter_char.

term_expansion(ulit_char) -->
    { Gs = [underscore_char,letter_char,decimal_digit_char] },
    % findall(ulit_char(C), (list_element(Gs, G), call(G, C))).
    findall((ulit_char(C) :- G_0), (list_element(Gs, G_1), G_0 =.. [G_1,C])).

ulit_char.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Processor character set.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(char) -->
    {   Gs = [
            graphic_char,
            ulit_char,
            solo_char,
            punctuation_char,
            layout_char,
            meta_char
        ]
    },
    findall((char(C) :- G_0), (list_element(Gs, G_1), G_0 =.. [G_1,C])).

char.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- flag(occurs_check, false).
:- library("pio").
:- library("format").

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

test :-
    once(phrase_from_file(map(identity, Cs0), [type(text)], "lexer2.pl")),
    list_foldl(token, Ts, Cs0, []),
    list_map(portray_clause(user_output), Ts),
    false.
