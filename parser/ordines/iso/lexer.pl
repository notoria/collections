:- library("dcg").
:- library("list").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tokens.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

tokens(Ts, Cs0, Cs) :-
    \+ ground(Cs0), !,
    throw(error(instantiation_error,tokens/2)).
tokens(Ts, Cs0, Cs) :-
    phrase(token_eager(token, Ts), Cs0, Cs1), !,
    Cs = Cs1.

token(T) --> layout_text_sequence, token(layout, T).
token(T) --> token(token, T).

/*
token(_, _, Cs0, Cs) :-
    \+ ground(Cs0), !,
    throw(error(instantiation_error,token//2)).
token(_, name(Es), Cs0, Cs) :-
    writeq(name), nl, flush_stream(user_output),
    time(phrase(name_token(Es), Cs0, Cs)), !,
    Cs = Cs1.
token(_, variable(Es), Cs0, Cs) :-
    writeq(variable), nl, flush_stream(user_output),
    time(phrase(variable_token(Es), Cs0, Cs)), !,
    Cs = Cs1.
token(_, integer(Es), Cs0, Cs) :-
    writeq(integer), nl, flush_stream(user_output),
    time(phrase(integer_token(Es), Cs0, Cs)), !,
    Cs = Cs1.
token(_, float_number(Es), Cs0, Cs) :-
    writeq(float_number), nl, flush_stream(user_output),
    time(phrase(float_number_token(Es), Cs0, Cs)), !,
    Cs = Cs1.
token(_, double_quoted_list(Es), Cs0, Cs) :-
    time(phrase(double_quoted_list_token(Es), Cs0, Cs)), !,
token(layout, open, Cs0, Cs) :-
    writeq(open), nl, flush_stream(user_output),
    time(phrase(open_token, Cs0, Cs)), !,
    Cs = Cs1.
token(token, open_ct, Cs0, Cs) :-
    writeq(open_ct), nl, flush_stream(user_output),
    time(phrase(open_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, close, Cs0, Cs) :-
    writeq(close), nl, flush_stream(user_output),
    time(phrase(close_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, open_list, Cs0, Cs) :-
    writeq(open_list), nl, flush_stream(user_output),
    time(phrase(open_list_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, close_list, Cs0, Cs) :-
    writeq(close_list), nl, flush_stream(user_output),
    time(phrase(close_list_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, open_curly, Cs0, Cs) :-
    writeq(open_curly), nl, flush_stream(user_output),
    time(phrase(open_curly_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, close_curly, Cs0, Cs) :-
    writeq(close_curly), nl, flush_stream(user_output),
    time(phrase(close_curly_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, ht_sep, Cs0, Cs) :-
    writeq(ht_sep), nl, flush_stream(user_output),
    time(phrase(head_tail_separator_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, comma, Cs0, Cs) :-
    writeq(comma), nl, flush_stream(user_output),
    time(phrase(comma_token, Cs0, Cs)), !,
    Cs = Cs1.
token(_, end, Cs0, Cs) :-
    writeq(end), nl, flush_stream(user_output),
    time(phrase(end_token, Cs0, Cs)), !,
    Cs = Cs1.
%*/

token(_, name(Cs)) --> name_token(Cs).
token(_, variable(Cs)) --> variable_token(Cs).
token(_, integer(Cs)) --> integer_token(Cs).
token(_, float_number(Cs)) --> float_number_token(Cs).
token(_, double_quoted_list(Cs)) --> double_quoted_list_token(Cs).
token(layout, open) --> open_token.
token(token, open_ct) --> open_token.
token(_, close) --> close_token.
token(_, open_list) --> open_list_token.
token(_, close_list) --> close_list_token.
token(_, open_curly) --> open_curly_token.
token(_, close_curly) --> close_curly_token.
token(_, ht_sep) --> head_tail_separator_token.
token(_, comma) --> comma_token.
token(_, end) --> end_token.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Layout text.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Greedy.
layout_text_sequence --> token_eager(layout_text, [_|_]), !.

layout_text(layout(Cs)) --> layout_char(Cs).
layout_text(comment(Cs)) --> comment(Cs).

comment(line(Cs)) --> single_line_comment(Cs).
comment(block(Cs)) --> bracketed_comment(Cs).

single_line_comment(Cs) -->
    end_line_comment_char(_), comment_text(Cs), new_line_char(_), !.

bracketed_comment(Cs) --> comment_open, comment_text(Cs), comment_close, !.

comment_open --> comment_1_char, comment_2_char.
comment_close --> comment_2_char, comment_1_char.
comment_text(Cs) --> token_lazy(char, Cs).

comment_1_char --> "/".
comment_2_char --> "*".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Names.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

name_token(Cs) --> letter_digit_token(Cs).
name_token(Cs) --> graphic_token(Cs), { list_map(dif(Cs), [".","/*"]) }.
name_token(Cs) --> quoted_token(Cs).
name_token(Cs) --> semicolon_token(Cs).
name_token(Cs) --> cut_token(Cs).

% Greedy.
letter_digit_token([C|Cs]) -->
    small_letter_char(C),
    token_eager(alphanumeric_char, Cs), !.

% Greedy.
graphic_token([C|Cs]) -->
    graphic_token_char(C),
    token_eager(graphic_token_char, Cs), !.

graphic_token_char(C) --> graphic_char(C).
graphic_token_char(C) --> backslash_char(C).

% Greedy.
quoted_token(Cs) -->
    single_quote_char(_),
    token_eager(single_quoted_item, Css), !,
    { list_append(Css, Cs) },
    single_quote_char(_).

single_quoted_item([C]) --> single_quoted_character(C).
single_quoted_item([]) --> continuation_escape_sequence.

continuation_escape_sequence --> backslash_char(_), new_line_char(_).

semicolon_token([C]) --> semicolon_char(C).

cut_token([C]) --> cut_char(C).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Quoted characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

single_quoted_character(C) --> non_quote_char(C).
single_quoted_character(C) --> single_quote_char(C), single_quote_char(C).
single_quoted_character(C) --> double_quote_char(C).
single_quoted_character(C) --> back_quote_char(C).

double_quoted_character(C) --> non_quote_char(C).
double_quoted_character(C) --> single_quote_char(C).
double_quoted_character(C) --> double_quote_char(C), double_quote_char(C).
double_quoted_character(C) --> back_quote_char(C).

back_quoted_character(C) --> non_quote_char(C).
back_quoted_character(C) --> single_quote_char(C).
back_quoted_character(C) --> double_quote_char(C).
back_quoted_character(C) --> back_quote_char(C), back_quote_char(C).

non_quote_char(C) --> graphic_char(C).
non_quote_char(C) --> alphanumeric_char(C).
non_quote_char(C) --> solo_char(C).
non_quote_char(C) --> space_char(C).
non_quote_char(C) --> meta_escape_sequence(C).
non_quote_char(C) --> control_escape_sequence(C).
non_quote_char(C) --> octal_escape_sequence(C).
non_quote_char(C) --> hexadecimal_escape_sequence(C).

meta_escape_sequence(C) --> backslash_char(_), meta_char(C0),
    { list_element([('\\')-('\\'),''''-'''','"'-'"','`'-'`'], C0-C) }.

control_escape_sequence(C) --> backslash_char(_), symbolic_control_char(C0),
    {   list_element(
            ['a'-'\a','b'-'\b','r'-'\r','f'-'\f','t'-'\t','n'-'\n','v'-'\v'],
            C0-C
        )
    }.

symbolic_control_char(C) --> symbolic_alert_char(C).
symbolic_control_char(C) --> symbolic_backspace_char(C).
symbolic_control_char(C) --> symbolic_carriage_return_char(C).
symbolic_control_char(C) --> symbolic_form_feed_char(C).
symbolic_control_char(C) --> symbolic_horizontal_tab_char(C).
symbolic_control_char(C) --> symbolic_new_line_char(C).
symbolic_control_char(C) --> symbolic_vertical_tab_char(C).

symbolic_alert_char('a') --> "a".
symbolic_backspace_char('b') --> "b".
symbolic_carriage_return_char('r') --> "r".
symbolic_form_feed_char('f') --> "f".
symbolic_horizontal_tab_char('t') --> "t".
symbolic_new_line_char('n') --> "n".
symbolic_vertical_tab_char('v') --> "v".

% Greedy.
octal_escape_sequence(C) -->
    backslash_char(_),
    octal_digit_char(C0),
    token_eager(octal_digit_char, Cs), !,
    backslash_char(_),
    { number_chars(N, ['0','o',C0|Cs]), char_code(C, N) }.

% Greedy.
hexadecimal_escape_sequence(C) -->
    backslash_char(_),
    symbolic_hexadecimal_char(C0),
    hexadecimal_digit_char(C1),
    token_eager(hexadecimal_digit_char, Cs), !,
    backslash_char(_),
    { number_chars(N, ['0',C0,C1|Cs]), char_code(C, N) }.

symbolic_hexadecimal_char('x') --> "x".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Variables.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

variable_token(Cs) -->
    anonymous_variable(Cs),
    eos.
variable_token(Cs), [C] -->
    anonymous_variable(Cs),
    [C], { atom(C), \+ phrase(named_variable(_), ['_',C]) }.
variable_token(Cs) -->
    named_variable(Cs).

anonymous_variable([C]) --> variable_indicator_char(C).

% Greedy.
named_variable([C0,C|Cs]) -->
    variable_indicator_char(C0),
    token_eager(alphanumeric_char, [C|Cs]), !.
named_variable([C|Cs]) -->
    capital_letter_char(C),
    token_eager(alphanumeric_char, Cs), !.

variable_indicator_char(C) --> underscore_char(C).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Integer numbers.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

integer_token(Cs) --> character_code_constant(Cs).
integer_token(Cs) --> binary_constant(Cs).
integer_token(Cs) --> octal_constant(Cs).
integer_token(Cs) --> hexadecimal_constant(Cs).
integer_token(Cs) --> integer_constant(Cs).

% Greedy.
integer_constant([C|Cs]) -->
    decimal_digit_char(C), token_eager(decimal_digit_char, Cs), !.

character_code_constant(['0',C0,C]) -->
    "0", single_quote_char(C0), single_quoted_character(C).

% Greedy.
binary_constant(Cs) -->
    binary_constant_indicator(Cs0),
    binary_digit_char(C),
    token_eager(binary_digit_char, Cs1), !,
    { list_append(Cs0, [C|Cs1], Cs) }.

binary_constant_indicator("0b") --> "0b".

% Greedy.
octal_constant(Cs) -->
    octal_constant_indicator(Cs0),
    octal_digit_char(C),
    token_eager(octal_digit_char, Cs1), !,
    { list_append(Cs0, [C|Cs1], Cs) }.

octal_constant_indicator("0o") --> "0o".

% Greedy.
hexadecimal_constant(Cs) -->
    hexadecimal_constant_indicator(Cs0),
    hexadecimal_digit_char(C),
    token_eager(hexadecimal_digit_char, Cs1), !,
    { list_append(Cs0, [C|Cs1], Cs) }.

hexadecimal_constant_indicator("0x") --> "0x".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Floating point numbers.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

float_number_token(Cs) -->
    integer_constant(Cs0),
    fraction(Cs1),
    exponent(Cs2),
    { list_append([Cs0,Cs1,Cs2], Cs) }.

% Greedy.
fraction([C0,C1|Cs]) -->
    decimal_point_char(C0),
    decimal_digit_char(C1),
    token_eager(decimal_digit_char, Cs), !.

% Greedy.
exponent([C|Cs]) --> exponent_char(C), sign(Cs0), integer_constant(Cs1), !,
    { list_append(Cs0, Cs1, Cs) }.
exponent([]) --> [].

sign([C]) --> '@sign'(C).
sign([]), [C] --> [C], { atom(C), \+ phrase('@sign'(_), [C]) }.
sign([]) --> eos.

'@sign'(C) --> negative_sign_char(C).
'@sign'(C) --> positive_sign_char(C).

positive_sign_char('+') --> "+".
negative_sign_char('-') --> "-".
decimal_point_char('.') --> ".".
exponent_char(C) --> [C], { list_element("eE", C) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Double quoted lists.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

double_quoted_string(Cs) -->
    double_quote_char(_),
    token_eager(double_quoted_item, Css), !,
    double_quoted_char(_),
    { list_append(Css, Cs) }.

double_quoted_item([C]) --> double_quoted_character(C).
double_quoted_item([]) --> continuation_escape_sequence.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Double quoted lists.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

double_quoted_list_token(Cs) -->
    double_quote_char(_),
    token_eager(double_quoted_item, Css), !,
    double_quote_char(_),
    { list_append(Css, Cs) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Back quoted strings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

back_quoted_string -->
    back_quote_char,
    back_quoted_items,
    back_quoted_char.

back_quoted_item --> back_quoted_character.
back_quoted_item --> continuation_escape_sequence.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Other tokens.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

open_token --> open_char(_).
close_token --> close_char(_).
open_list_token --> open_list_char(_).
close_list_token --> close_list_char(_).
open_curly_token --> open_curly_char(_).
close_curly_token --> close_curly_char(_).
head_tail_separator_token --> head_tail_separator_char(_).
comma_token --> comma_char(_).

end_token --> end_char, eos.
end_token, [C] --> end_char, layout_char(C).
end_token, "%" --> end_char, end_line_comment_char(_).

end_char --> ".".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Processor character set.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

char(C) --> graphic_char(C).
char(C) --> alphanumeric_char(C).
char(C) --> solo_char(C).
char(C) --> layout_char(C).
char(C) --> meta_char(C).
% char(C) --> [C], { portray_clause(user_error, accepting(C)) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graphic characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

graphic_char(C) --> [C], { list_element("#$&*+-./:<=>?@^~", C) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Alphanumeric characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

alphanumeric_char(C) --> alpha_char(C).
alphanumeric_char(C) --> decimal_digit_char(C).

alpha_char(C) --> underscore_char(C).
alpha_char(C) --> letter_char(C).

letter_char(C) --> capital_letter_char(C).
letter_char(C) --> small_letter_char(C).

small_letter_char(C) -->
    [C], { list_element("abcdefghijklmnopqrstuvwxyz", C) }.
capital_letter_char(C) -->
    [C], { list_element("ABCDEFGHIJKLMNOPQRSTUVWXYZ", C) }.
decimal_digit_char(C) -->
    [C], { list_element("0123456789", C) }.
binary_digit_char(C) -->
    [C], { list_element("01", C) }.
octal_digit_char(C) -->
    [C], { list_element("01234567", C) }.
hexadecimal_digit_char(C) -->
    [C], { list_element("0123456789AaBbCcDdEeFf", C) }.
underscore_char('_') --> "_".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Solo characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

solo_char(C) --> cut_char(C).
solo_char(C) --> open_char(C).
solo_char(C) --> close_char(C).
solo_char(C) --> comma_char(C).
solo_char(C) --> semicolon_char(C).
solo_char(C) --> open_list_char(C).
solo_char(C) --> close_list_char(C).
solo_char(C) --> open_curly_char(C).
solo_char(C) --> close_curly_char(C).
solo_char(C) --> head_tail_separator_char(C).
solo_char(C) --> end_line_comment_char(C).

cut_char('!') --> "!".
open_char('(') --> "(".
close_char(')') --> ")".
comma_char(',') --> ",".
semicolon_char(';') --> ";".
open_list_char('[') --> "[".
close_list_char(']') --> "]".
open_curly_char('{') --> "{".
close_curly_char('}') --> "}".
head_tail_separator_char('|') --> "|".
end_line_comment_char('%') --> "%".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Layout characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

layout_char(C) --> space_char(C).
layout_char(C) --> horizontal_tab_char(C).
layout_char(C) --> new_line_char(C).

space_char(' ') --> " ".
horizontal_tab_char('\t') --> "\t".
new_line_char('\n') --> "\n".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

meta_char(C) --> backslash_char(C).
meta_char(C) --> single_quote_char(C).
meta_char(C) --> double_quote_char(C).
meta_char(C) --> back_quote_char(C).

backslash_char('\\') --> "\\".
single_quote_char('''') --> "'".
double_quote_char('"') --> """".
back_quote_char('`') --> "`".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Consumer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

eos([], []).
% eos --> call(eos_).

token_lazy(_G__1, []) --> [].
token_lazy(G__1, [E|Es]) --> call(G__1, E), token_lazy(G__1, Es).

token_eager(G__1, [E|Es]) --> call(G__1, E), token_eager(G__1, Es).
token_eager(_G__1, []) --> [].

token_identity(E) --> [E].

token_complete(G__1), [C] --> [C], { atom(C), \+ phrase(G__1, [C]) }.
token_complete(_) --> eos.

token_complete(G__1) --> call(G__1, _), !, { false }.
token_complete(_) --> [].
