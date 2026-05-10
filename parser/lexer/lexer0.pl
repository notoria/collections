:- module(lexer, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists), [append/2, append/3, member/2]).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tokens.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term --> tokens.

read_term --> term, end, !.

% Greedy.
tokens --> token, tokens.
tokens --> [].

token --> name, !.
token --> variable, !.
token --> float_number, !. % 3
token --> integer, !. % 2
token --> double_quoted_list, !.
token --> open, !.
token --> open_ct, !.
token --> close, !.
token --> open_list, !.
token --> close_list, !.
token --> open_curly, !.
token --> close_curly, !.
token --> ht_sep, !.
token --> comma, !.

name --> (layout_text_sequence '|' []), name_token.
variable --> (layout_text_sequence '|' []), variable_token.
integer --> (layout_text_sequence '|' []), integer_token.
float_number --> (layout_text_sequence '|' []), float_number_token.
double_quoted_list -->
    (layout_text_sequence '|' []), double_quoted_list_token.
open --> layout_text_sequence, open_token.
open_ct --> open_token.
close --> (layout_text_sequence '|' []), close_token.
open_list --> (layout_text_sequence '|' []), open_list_token.
close_list --> (layout_text_sequence '|' []), close_list_token.
open_curly --> (layout_text_sequence '|' []), open_curly_token.
close_curly --> (layout_text_sequence '|' []), close_curly_token.
ht_sep --> (layout_text_sequence '|' []), head_tail_separator_token.
comma --> (layout_text_sequence '|' []), comma_token.

end --> (layout_text_sequence '|' []), end_token.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Layout text.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

layout_text_sequence --> layout_text, layout_texts.

% Greedy.
layout_texts --> layout_text, layout_texts.
layout_texts --> [].

layout_text --> layout_char, !.
layout_text --> comment, !.

comment --> single_line_comment, !.
comment --> bracketed_comment, !.

single_line_comment --> end_line_comment_char, comment_text, new_line_char.
% Greedy. The order is important.
% single_line_comment -->
%     end_line_comment_char, comment_text, new_line_char, !.
% single_line_comment -->
%     end_line_comment_char, comment_text, [_], !, { false }.
% single_line_comment --> end_line_comment_char, comment_text.

bracketed_comment --> comment_open, comment_text, comment_close.

comment_open --> comment_1_char, comment_2_char.
comment_close --> comment_2_char, comment_1_char.
comment_text --> chars.

comment_1_char --> "/".
comment_2_char --> "*".

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Names.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

name_token --> letter_digit_token, !.
name_token --> graphic_token, !.
name_token --> quoted_token, !.
name_token --> semicolon_token, !.
name_token --> cut_token, !.

letter_digit_token --> small_letter_char, alphanumeric_chars.

graphic_token --> ".", layout_char, !, { false }.
graphic_token --> ".", end_line_comment_char, !, { false }.
graphic_token --> graphic_token_char, graphic_token_chars.

% Greedy.
graphic_token_chars --> graphic_token_char, graphic_token_chars.
graphic_token_chars --> [].

graphic_token_char --> graphic_char, !.
graphic_token_char --> backslash_char, !.

quoted_token -->
    single_quote_char,
    single_quoted_items,
    single_quote_char.

% Greedy.
single_quoted_items -->
    single_quoted_item,
    single_quoted_items.
single_quoted_items --> [].

single_quoted_item --> single_quoted_character, !.
single_quoted_item --> continuation_escape_sequence, !.

continuation_escape_sequence --> backslash_char, new_line_char.

semicolon_token --> semicolon_char.

cut_token --> cut_char.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Quoted characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

single_quoted_character --> non_quote_char, !.
single_quoted_character --> single_quote_char, single_quote_char, !.
single_quoted_character --> double_quote_char, !.
single_quoted_character --> back_quote_char, !.

double_quoted_character --> non_quote_char, !.
double_quoted_character --> single_quote_char, !.
double_quoted_character --> double_quote_char, double_quote_char, !.
double_quoted_character --> back_quote_char, !.

back_quoted_character --> non_quote_char, !.
back_quoted_character --> single_quote_char, !.
back_quoted_character --> double_quote_char, !.
back_quoted_character --> back_quote_char, back_quote_char, !.

non_quote_char --> graphic_char, !.
non_quote_char --> alphanumeric_char, !.
non_quote_char --> solo_char, !.
non_quote_char --> space_char, !.
non_quote_char --> meta_escape_sequence, !.
non_quote_char --> control_escape_sequence, !.
non_quote_char --> octal_escape_sequence, !.
non_quote_char --> hexadecimal_escape_sequence, !.

meta_escape_sequence --> backslash_char, meta_char,
    { member(C0-C, [('\\')-('\\'), ''''-'''', '"'-'"', '`'-'`']), ! }.

control_escape_sequence --> backslash_char, symbolic_control_char,
    {   member(
            C0-C,
            [
                'a'-'\a',
                'b'-'\b',
                'r'-'\r',
                'f'-'\f',
                't'-'\t',
                'n'-'\n',
                'v'-'\v'
            ]
        ), !
    }.

symbolic_control_char --> symbolic_alert_char, !.
symbolic_control_char --> symbolic_backspace_char, !.
symbolic_control_char --> symbolic_carriage_return_char, !.
symbolic_control_char --> symbolic_form_feed_char, !.
symbolic_control_char --> symbolic_horizontal_tab_char, !.
symbolic_control_char --> symbolic_new_line_char, !.
symbolic_control_char --> symbolic_vertical_tab_char, !.

symbolic_alert_char --> "a".
symbolic_backspace_char --> "b".
symbolic_carriage_return_char --> "r".
symbolic_form_feed_char --> "f".
symbolic_horizontal_tab_char --> "t".
symbolic_new_line_char --> "n".
symbolic_vertical_tab_char --> "v".

octal_escape_sequence -->
    backslash_char,
    octal_digit_char,
    octal_digit_chars,
    backslash_char.

hexadecimal_escape_sequence -->
    backslash_char,
    symbolic_hexadecimal_char,
    hexadecimal_digit_char,
    hexadecimal_digit_chars,
    backslash_char.

symbolic_hexadecimal_char --> "x".

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Variables.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

variable_token --> named_variable, !. % 1
variable_token --> anonymous_variable, !. % 0

anonymous_variable --> variable_indicator_char.

named_variable -->
    variable_indicator_char, !,
    alphanumeric_char,
    alphanumeric_chars.
named_variable -->
    capital_letter_char, !,
    alphanumeric_chars.

variable_indicator_char --> underscore_char.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Integer numbers.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

integer_token --> character_code_constant, !.
integer_token --> binary_constant, !.
integer_token --> octal_constant, !.
integer_token --> hexadecimal_constant, !.
integer_token --> integer_constant, !.

integer_constant --> decimal_digit_char, decimal_digit_chars.

character_code_constant -->
    "0", single_quote_char, single_quoted_character.

binary_constant -->
    binary_constant_indicator,
    binary_digit_char,
    binary_digit_chars.

binary_constant_indicator --> "0b".

octal_constant -->
    octal_constant_indicator,
    octal_digit_char,
    octal_digit_chars.

octal_constant_indicator --> "0o".

hexadecimal_constant -->
    hexadecimal_constant_indicator,
    hexadecimal_digit_char,
    hexadecimal_digit_chars.

hexadecimal_constant_indicator --> "0x".

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Floating point numbers.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

float_number_token -->
    integer_constant,
    fraction,
    (exponent '|' []), !.

fraction -->
    decimal_point_char,
    decimal_digit_char,
    decimal_digit_chars.

exponent --> exponent_char, sign, integer_constant.

% Greedy.
sign --> negative_sign_char, !.
sign --> (positive_sign_char '|' []), !.

positive_sign_char --> "+".
negative_sign_char --> "-".
decimal_point_char --> ".".
exponent_char --> [C], { member(C, "eE"), ! }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Double quoted lists.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

double_quoted_string -->
    double_quote_char,
    double_quoted_item,
    double_quoted_char,
    append.

% Greedy.
double_quoted_items -->
    double_quoted_item, double_quoted_items.
double_quoted_items --> [].

double_quoted_item --> double_quoted_character, !.
double_quoted_item --> continuation_escape_sequence, !.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Double quoted lists.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

double_quoted_list_token -->
    double_quote_char,
    double_quoted_items,
    double_quote_char.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Back quoted strings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

back_quoted_string -->
    back_quote_char,
    back_quoted_items,
    back_quoted_char.

% Greedy.
back_quoted_items --> back_quoted_item, back_quoted_items.
back_quoted_items --> [].

back_quoted_item --> back_quoted_character, !.
back_quoted_item --> continuation_escape_sequence, !.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Other tokens.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

open_token --> open_char.
close_token --> close_char.
open_list_token --> open_list_char.
close_list_token --> close_list_char.
open_curly_token --> open_curly_char.
close_curly_token --> close_curly_char.
head_tail_separator_token --> head_tail_separator_char.
comma_token --> comma_char.

% The order is important.
% Greedy. TODO: Find better.
end_token --> end_char, layout_char, !.
end_token, "%" --> end_char, end_line_comment_char, !.
end_token --> end_char, [_], !, { false }.
end_token --> end_char.

end_char --> ".".

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Processor character set.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Not greedy.
chars --> [].
chars --> char, chars.

char --> graphic_char, !.
char --> alphanumeric_char, !.
char --> solo_char, !.
char --> layout_char, !.
char --> meta_char, !.
char(C) --> [C], { write('Accepting: \''), write(C), write(''''), nl }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graphic characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

graphic_char --> [C], { member(C, "#$&*+-./:<=>?@^~"), ! }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Alphanumeric characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Greedy.
alphanumeric_chars -->
    alphanumeric_char,
    alphanumeric_chars.
alphanumeric_chars --> [].

alphanumeric_char --> alpha_char, !.
alphanumeric_char --> decimal_digit_char, !.

alpha_char --> underscore_char, !.
alpha_char --> letter_char, !.

letter_char --> capital_letter_char, !.
letter_char --> small_letter_char, !.

% Greedy.
decimal_digit_chars --> decimal_digit_char, decimal_digit_chars.
decimal_digit_chars --> [].
% Greedy.
binary_digit_chars --> binary_digit_char, binary_digit_chars.
binary_digit_chars --> [].
% Greedy.
octal_digit_chars --> octal_digit_char, octal_digit_chars.
octal_digit_chars --> [].
% Greedy.
hexadecimal_digit_chars -->
    hexadecimal_digit_char, hexadecimal_digit_chars.
hexadecimal_digit_chars --> [].

small_letter_char --> [C], { member(C, "abcdefghijklmnopqrstuvwxyz"), ! }.
capital_letter_char --> [C], { member(C, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"), ! }.
decimal_digit_char --> [C], { member(C, "0123456789"), ! }.
binary_digit_char --> [C], { member(C, "01"), ! }.
octal_digit_char --> [C], { member(C, "01234567"), ! }.
hexadecimal_digit_char --> [C], { member(C, "0123456789AaBbCcDdEeFf"), ! }.
underscore_char --> "_".

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Solo characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

solo_char --> cut_char, !.
solo_char --> open_char, !.
solo_char --> close_char, !.
solo_char --> comma_char, !.
solo_char --> semicolon_char, !.
solo_char --> open_list_char, !.
solo_char --> close_list_char, !.
solo_char --> open_curly_char, !.
solo_char --> close_curly_char, !.
solo_char --> head_tail_separator_char, !.
solo_char --> end_line_comment_char, !.

cut_char --> "!".
open_char --> "(".
close_char --> ")".
comma_char --> ",".
semicolon_char --> ";".
open_list_char --> "[".
close_list_char --> "]".
open_curly_char --> "{".
close_curly_char --> "}".
head_tail_separator_char --> "|".
end_line_comment_char --> "%".

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Layout characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

layout_char --> space_char, !.
layout_char --> horizontal_tab_char, !.
layout_char --> new_line_char, !.

space_char --> " ".
horizontal_tab_char --> "\t".
new_line_char --> "\n".

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

meta_char --> backslash_char, !.
meta_char --> single_quote_char, !.
meta_char --> double_quote_char, !.
meta_char --> back_quote_char, !.

backslash_char --> "\\".
single_quote_char --> "'".
double_quote_char --> """".
back_quote_char --> "`".
