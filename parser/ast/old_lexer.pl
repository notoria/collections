:- module(lexer, []).

:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(reif)).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

% ---- Lexer

% state(S0, S): S0 = s(Input, Output)


term --> tokens.

tokens --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   \+ phrase(token, [s(Cs, [])], _)  % Bad.
        )
    }.
tokens -->
    token,
    tokens.

read_term(Cs0, Cs, Ts) -->
    state(s(Cs0, [])),
    read_term,
    state(s(Cs, Ts)).

read_term --> term, end.

token --> name.  % 01
token --> variable.  % 02
token --> float_number, !.  % 04
token --> integer, !.  % 03
token --> double_quoted_list.  % 05
token --> open.  % 06
token --> open_ct.  % 07
token --> close.  % 08
token --> open_list.  % 09
token --> close_list.  % 10
token --> open_curly.  % 11
token --> close_curly.  % 12
token --> ht_sep.  % 13
token --> comma.  % 14

name --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], [s(Cs1, _)]) ->
            phrase(name_token, [s(Cs1, [])], [s(Cs, _)])
        ;   phrase(name_token, [s(Cs0, [])], [s(Cs, _)]),
            Cs1 = Cs0
        ),
        % append/3 is likely killing the performance.
        % length(Cs, N),
        % length(Cs1, N1),
        % Nr is N - N1,
        % length(Result, Nr),
        once(append(Result, Cs, Cs1)),
        S = s(Cs, [name(Result)|Stack])
    }.

variable --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], [s(Cs1, _)]) ->
            phrase(variable_token, [s(Cs1, _)], [s(Cs, _)])
        ;   phrase(variable_token, [s(Cs0, [])], [s(Cs, _)]),
            Cs1 = Cs0
        ),
        once(append(Result, Cs, Cs1)),
        S = s(Cs, [variable(Result)|Stack])
    }.

integer --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], [s(Cs1, _)]) ->
            phrase(integer_token, [s(Cs1, _)], [s(Cs, _)])
        ;   phrase(integer_token, [s(Cs0, [])], [s(Cs, _)]),
            Cs1 = Cs0
        ),
        once(append(Result, Cs, Cs1)),
        S = s(Cs, [integer(Result)|Stack])
    }.

float_number --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], [s(Cs1, _)]) ->
            phrase(float_number_token, [s(Cs1, _)], [s(Cs, _)])
        ;   phrase(float_number_token, [s(Cs0, [])], [s(Cs, _)]),
            Cs1 = Cs0
        ),
        once(append(Result, Cs, Cs1)),
        S = s(Cs, [float_number(Result)|Stack])
    }.

double_quoted_list --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], [s(Cs1, _)]) ->
            phrase(double_quoted_list_token, [s(Cs1, _)], [s(Cs, _)])
        ;   phrase(double_quoted_list_token, [s(Cs0, [])], [s(Cs, _)]),
            Cs1 = Cs0
        ),
        once(append(Result, Cs, Cs1)),
        S = s(Cs, [double_quoted_list(Result)|Stack])
    }.

open --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((layout_text_sequence, open_token), [s(Cs0, [])], [s(Cs, _)]),
        S = s(Cs, [open|Stack])
    }.

open_ct --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(open_token, [s(Cs0, [])], [s(Cs, _)]),
        S = s(Cs, [open_ct|Stack])
    }.

close --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_token, S1, [s(Cs, _)])
        ;   phrase(close_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [close|Stack])
    }.

open_list --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(open_list_token, S1, [s(Cs, _)])
        ;   phrase(open_list_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [open_list|Stack])
    }.

close_list --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_list_token, S1, [s(Cs, _)])
        ;   phrase(close_list_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [close_list|Stack])
    }.

open_curly --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(open_curly_token, S1, [s(Cs, _)])
        ;   phrase(open_curly_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [open_curly|Stack])
    }.

close_curly --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_curly_token, S1, [s(Cs, _)])
        ;   phrase(close_curly_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [close_curly|Stack])
    }.

ht_sep --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(head_tail_separator_token, S1, [s(Cs, _)])
        ;   phrase(head_tail_separator_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [ht_sep|Stack])
    }.

comma --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(comma_token, S1, [s(Cs, _)])
        ;   phrase(comma_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [comma|Stack])
    }.

end --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(end_token, S1, [s(Cs, _)])
        ;   phrase(end_token, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, [end|Stack])
    }.

layout_text_sequence --> layout_text, layout_texts.

layout_texts --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C] -> maplist(dif(C), " \t\n%")
        ;   Cs = [C0, C1|_] ->
            maplist(dif(C0), " \t\n%"),
            % maplist(dif(C1), " \t\n"),
            dif([C0, C1], "/*")
        )
    }.
layout_texts -->
    layout_text,
    layout_texts.

layout_text --> layout_char.
layout_text --> comment.

comment --> single_line_comment.
comment --> bracketed_comment.

single_line_comment --> end_line_comment_char, comment_text_, new_line_char.  % Cut?
single_line_comment --> end_line_comment_char, comment_text_.  % New

% single_line_comment --> state(S0, S),
%     {   S0 = s(Cs0, _),
%         % phrase((end_line_comment_char, chars), [s(Cs0, [])], S1),
%         phrase((end_line_comment_char, comment_text_),
%             [s(Cs0, [])], S1),
%         (   phrase(new_line_char, S1, [s(Cs, _)]) -> true
%         ;   S1 = [s(Cs, _)]  % New
%         ),
%         next_state(Cs, single_line_comment(Result), S0, S)
%     }.

comment_text_ --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true  % New
        ;   Cs = ['\n'|_]
        )
    }.
comment_text_ --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        dif(C, '\n'),
        S = s(Cs, Stack)
    },
    comment_text_.

% bracketed_comment --> comment_open, chars, comment_close.
bracketed_comment --> comment_open, comment_text12, comment_close.

% FIXME
comment_text12 --> state(S),
    { S = s(['*', '/'|_], _) }.
comment_text12 --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   Cs0 = [] -> false
        ;   Cs0 = [_] -> false
        ;   Cs0 = [C0, C1|Cs1] ->
            dif([C0, C1], ['*', '/']),
            Cs = [C1|Cs1],
            S = s(Cs, Stack)
        )
    },
    comment_text12.

comment_open --> comment_1_char, comment_2_char.

comment_close --> comment_2_char, comment_1_char.

comment_1_char --> state(s(['/'|Cs], Stack), s(Cs, Stack)).

comment_2_char --> state(s(['*'|Cs], Stack), s(Cs, Stack)).

name_token --> letter_digit_token.
name_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(graphic_token, [s(Cs0, [])], [s(Cs, _)]),
        (   append(".", Cs, Cs0) ->
            (   Cs = "" -> false
            ;   Cs = [C|_] ->
                maplist(dif(C), " \t\n%")
            )
        ;   true
        ),
        S = s(Cs, Stack)
    }.
name_token --> quoted_token.
name_token --> semicolon_token.
name_token --> cut_token.

letter_digit_token --> small_letter_char, alphanumeric_chars.

graphic_token --> graphic_token_char, graphic_token_chars.

graphic_token_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] ->
            true
        ;   Cs = [C|_] ->
            % Greedy.
            maplist(dif(C), "\\#$&*+-./:<=>?@^~")
        )
    }.
graphic_token_chars -->
    graphic_token_char,
    graphic_token_chars.

graphic_token_char --> graphic_char.
graphic_token_char --> backslash_char.

quoted_token -->
    single_quote_char,
    single_quoted_items,
    single_quote_char.  % Cut?
% quoted_token -->
%     single_quote_char,
%     single_quote_char.

% quoted_token --> state(S0, S),
%     % Error with: Cs = "'\''", but correct with: Cs = ['\'', '\\', '\'', '\']
%     {   S0 = s(Cs0, _),
%         % phrase((single_quote_char, single_quoted_items, single_quote_char),
%         %    [s(Cs0, [])], [s(Cs, _)]),
%         phrase(single_quote_char, [s(Cs0, [])], S1),
%         (   phrase(single_quoted_items, S1, S2) -> true
%         ;   S2 = S1
%         ),
%         phrase(single_quote_char, S2, [s(Cs, R-U)]),
%         % next_state(Cs, R, S0, S)
%         insert(Cs, R-U, S0, S)
%     }.

single_quoted_items --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   \+ phrase(single_quoted_item, [S], _) -> true  % Bad.
        )
    }.
single_quoted_items -->
    single_quoted_item,
    single_quoted_items.

single_quoted_item --> single_quoted_character.
single_quoted_item --> continuation_escape_sequence.

continuation_escape_sequence --> backslash_char, new_line_char.

semicolon_token --> semicolon_char.

cut_token --> cut_char.

single_quoted_character --> non_quote_char.
single_quoted_character --> single_quote_char, single_quote_char.
single_quoted_character --> double_quote_char.
single_quoted_character --> back_quote_char.

double_quoted_character --> non_quote_char.
double_quoted_character --> single_quote_char.
double_quoted_character --> double_quote_char, double_quote_char.
double_quoted_character --> back_quote_char.

% TODO: Finish?
% double_quoted_character --> state(S0, S),
%     {   S0 = s(Cs0, _),
%         member(Shift, [non_quote_char, single_quote_char,
%             (double_quote_char, double_quote_char), back_quote_char]),
%         phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
%         % next_state(Cs, R, S0, S)
%         insert(Cs, R-U, S0, S)
%     }.

back_quoted_character --> non_quote_char.
back_quoted_character --> single_quote_char.
back_quoted_character --> double_quote_char.
back_quoted_character --> back_quote_char, back_quote_char.

% TODO: Finish?
% back_quoted_character --> state(S0, S),
%     {   S0 = s(Cs0, _),
%         member(Shift, [non_quote_char, single_quote_char, double_quote_char,
%             (back_quote_char, back_quote_char)]),
%         phrase(Shift, [s(Cs0, [])], [s(Cs, _)]),
%         next_state(Cs, Result, S0, S)
%     }.

non_quote_char --> graphic_char.
non_quote_char --> alphanumeric_char.
non_quote_char --> solo_char.
non_quote_char --> space_char.
non_quote_char --> { format("meta_escape_sequence\n", []) }, meta_escape_sequence.
non_quote_char --> control_escape_sequence.
non_quote_char --> octal_escape_sequence.
non_quote_char --> hexadecimal_escape_sequence.

% TODO: Finish?
% non_quote_char --> state(S0, S),
%     {   S0 = s(Cs0, _),
%         member(Shift, [graphic_char, alphanumeric_char, solo_char, space_char,
%             meta_escape_sequence, control_escape_sequence,
%             octal_escape_sequence, hexadecimal_escape_sequence]),
%         phrase(Shift, [s(Cs0, [])], [s(Cs, _)]),
%         next_state(Cs, Result, S0, S)
%     }.

meta_escape_sequence --> backslash_char, meta_char.

control_escape_sequence --> backslash_char.

symbolic_control_char --> symbolic_alert_char.
symbolic_control_char --> symbolic_backspace_char.
symbolic_control_char --> symbolic_carriage_return_char.
symbolic_control_char --> symbolic_form_feed_char.
symbolic_control_char --> symbolic_horizontal_tab_char.
symbolic_control_char --> symbolic_new_line_char.
symbolic_control_char --> symbolic_vertical_tab_char.

% symbolic_control_char --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         member(Shift, [symbolic_alert_char, symbolic_backspace_char,
%             symbolic_carriage_return_char, symbolic_form_feed_char,
%             symbolic_horizontal_tab_char, symbolic_new_line_char,
%             symbolic_vertical_tab_char]),
%         phrase(Shift, [s(Cs0, [])], [s(Cs, _)]),
%         S = s(Cs, Stack)
%     }.

symbolic_alert_char --> state(s(['\a'|Cs], Stack), s(Cs, Stack)).

symbolic_backspace_char --> state(s(['\b'|Cs], Stack), s(Cs, Stack)).

symbolic_carriage_return_char --> state(s(['\r'|Cs], Stack), s(Cs, Stack)).

symbolic_form_feed_char --> state(s(['\f'|Cs], Stack), s(Cs, Stack)).

symbolic_horizontal_tab_char --> state(s(['\t'|Cs], Stack), s(Cs, Stack)).

symbolic_new_line_char --> state(s(['\n'|Cs], Stack), s(Cs, Stack)).

symbolic_vertical_tab_char --> state(s(['\v'|Cs], Stack), s(Cs, Stack)).

octal_escape_sequence -->
    backslash_char,
    octal_digit_char,
    octal_digit_chars,
    backslash_char.

% octal_escape_sequence --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         phrase((backslash_char, octal_digit_char, octal_digit_chars, backslash_char), [s(Cs0, [])], [s(Cs, _)]),
%         S = s(Cs, Stack)
%     }.

hexadecimal_escape_sequence -->
    backslash_char,
    symbolic_hexadecimal_char,
    hexadecimal_digit_char,
    hexadecimal_digit_chars,
    backslash_char.

symbolic_hexadecimal_char --> state(s(['x'|Cs], Stack), s(Cs, Stack)).

variable_token --> anonymous_variable.
variable_token --> named_variable.

% variable_token --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         member(Shift, [anonymous_variable, named_variable]),
%         phrase(Shift, [s(Cs0, [])], [s(Cs, _)]),
%         S = s(Cs, Stack)
%     }.

anonymous_variable --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(variable_indicator_char, [s(Cs0, [])], [s(Cs, _)]),
        (   Cs = [C|_] ->
            maplist(dif(C),
                "_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        ;   true
        ),
        S = s(Cs, Stack)
    }.

named_variable -->
    variable_indicator_char,
    alphanumeric_char,
    alphanumeric_chars. % Cut?
named_variable -->
    capital_letter_char,
    alphanumeric_chars.

% TODO: Finish?
% named_variable --> state(S0, S),
%     {   S0 = s(Cs0, _),
%         (   phrase(variable_indicator_char, [s(Cs0, [])], S1),
%             phrase(alphanumeric_char, S1, S2),
%             phrase(alphanumeric_chars, S2, S3) %-> true
%         ;   phrase(capital_letter_char, [s(Cs0, [])], S1),
%             phrase(alphanumeric_chars, S1, S2) , S3 = S2
%         ),
%         S3 = [s(Cs, _)],
%         next_state(Cs, named_variable(Result), S0, S)
%     }.

alphanumeric_chars --> state(S),  % Nothing is allowed.
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] ->  % Not nice.
            maplist(dif(C),
                "_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        )
    }.
alphanumeric_chars -->
    alphanumeric_char,
    alphanumeric_chars.

variable_indicator_char --> underscore_char.

integer_token --> character_code_constant.
integer_token --> binary_constant.
integer_token --> octal_constant.
integer_token --> hexadecimal_constant.
integer_token --> integer_constant.

% TODO: Finish
% integer_token --> state(S0, S),
%     {   S0 = s(Cs0, _),
%         % member(Shift, [integer_constant, character_code_constant,
%         %     binary_constant, octal_constant, hexadecimal_constant]),
%         member(Shift, [character_code_constant, binary_constant,
%             octal_constant, hexadecimal_constant, integer_constant]),
%         phrase(Shift, [s(Cs0, [])], [s(Cs, [Result0]-[])]) ->
%         Result0 =.. [_, Result1],
%         number_chars(Result, Result1),
%         next_state(Cs, Result, S0, S)
%     }.

integer_constant --> decimal_digit_char, decimal_digit_chars.

character_code_constant --> state(S0, S),
    {   S0 = s(['0'|Cs0], Stack),
        phrase((single_quote_char, single_quoted_character), [s(Cs0, [])],
            [s(Cs, _)]),
        S = s(Cs, Stack)
    }.

binary_constant -->
    binary_constant_indicator,
    binary_digit_char,
    binary_digit_chars.

% binary_constant --> state(S0, S),
%     {   S0 = s(Cs0, _),
%         % phrase(binary_constant_indicator, [s(Cs0, [])], S1),
%         % phrase(binary_digit_char, S1, S2),
%         % phrase(binary_digit_chars, S2, [s(Cs, _)]),
%         phrase((binary_constant_indicator, binary_digit_char, binary_digit_chars), [s(Cs0, [])], [s(Cs, _)]),
%         S = s(Cs, Stack)
%     }.

binary_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "01")
        )
    }.
binary_digit_chars -->
    binary_digit_char,
    binary_digit_chars.

binary_constant_indicator --> state(s(['0', 'b'|Cs], Stack), s(Cs, Stack)).

octal_constant -->
    octal_constant_indicator,
    octal_digit_char,
    octal_digit_chars.

% octal_constant --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         % phrase(octal_constant_indicator, [s(Cs0, [])], S1),
%         % phrase(octal_digit_char, S1, S2),
%         % phrase(octal_digit_chars, S2, [s(Cs, _)]),
%         phrase((octal_constant_indicator, octal_digit_char, octal_digit_chars),
%             [s(Cs0, [])], [s(Cs, _)]),
%         S = s(Cs, Stack)
%     }.

octal_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "01234567")
        )
    }.
octal_digit_chars -->
    octal_digit_char,
    octal_digit_chars.

octal_constant_indicator --> state(s(['0', 'o'|Cs], Stack), s(Cs, Stack)).

hexadecimal_constant -->
    hexadecimal_constant_indicator,
    hexadecimal_digit_char,
    hexadecimal_digit_chars.

% hexadecimal_constant --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         % phrase(hexadecimal_constant_indicator, [s(Cs0, [])], S1),
%         % phrase(hexadecimal_digit_char, S1, S2),
%         % phrase(hexadecimal_digit_chars, S2, [s(Cs, _)]),
%         phrase((hexadecimal_constant_indicator, hexadecimal_digit_char, hexadecimal_digit_chars), [s(Cs0, [])], [s(Cs, _)]),
%         S = s(Cs, Stack)
%     }.

hexadecimal_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "012345678AaBbCcDdEeFf")
        )
    }.
hexadecimal_digit_chars -->
    hexadecimal_digit_char,
    hexadecimal_digit_chars.

hexadecimal_constant_indicator --> state(s(['0', 'x'|Cs], Stack), s(Cs, Stack)).

float_number_token --> integer_constant, fraction, exponent.  % Cut?
float_number_token --> integer_constant, fraction.

% float_number_token --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         phrase(integer_constant, [s(Cs0, [])], S1),
%         phrase(fraction, S1, S2),
%         (   phrase(exponent, S2, S3) -> true
%         ;   S3 = S2
%         ),
%         S3 = s(Cs, _),
%         S = s(Cs, Stack)
%     }.

fraction --> decimal_point_char, decimal_digit_char, decimal_digit_chars.

decimal_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true  % TODO: check?
        ;   Cs = [C|_] -> maplist(dif(C), "0123456789")
        )
    }.
decimal_digit_chars -->
    decimal_digit_char,
    decimal_digit_chars.

exponent --> exponent_char, sign, integer_constant.

sign --> negative_sign_char.
sign --> positive_sign_char.
sign --> state(S, S).  % No sign?

% sign --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         (   member(Shift, [negative_sign_char, positive_sign_char]),
%             phrase(Shift, [s(Cs0, [])], [s(Cs, _)]) ->
%             S = s(Cs, Stack)
%         ;   S = s(Cs0, Stack)  % No sign.
%         )
%     }.

positive_sign_char --> state(s(['+'|Cs], Stack), s(Cs, Stack)).

negative_sign_char --> state(s(['-'|Cs], Stack), s(Cs, Stack)).

decimal_point_char --> state(s(['.'|Cs], Stack), s(Cs, Stack)).

exponent_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "Ee"),
        S = s(Cs, Stack)
    }.

double_quoted_list_token -->
    double_quote_char,
    double_quoted_items,
    double_quote_char.

double_quoted_items --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = ['"'|_] -> true
        )
    }.
double_quoted_items -->
    double_quoted_item,
    double_quoted_items.

double_quoted_item --> double_quoted_character.
double_quoted_item --> continuation_escape_sequence.

%back_quoted_string --> state(S0, S),
%    {   S0 = s(Cs0, _),
%        phrase((back_quoted_char, back_quoted_items, back_quoted_char),
%            [s(Cs0, [])], [s(Cs, _)]),
%        next_state(Cs, Result, S0, S)
%    }.
%
%back_quoted_items --> state(S),
%    {   S = s(Cs, _),
%        (   Cs = [] -> true
%        ;   Cs = ['`'|_] -> true
%        )
%    }.
%back_quoted_items -->
%    back_quoted_item,
%    back_quoted_items.
%
%back_quoted_item --> state(S0, S),
%    {   S0 = s(Cs0, _),
%        member(Shift, [back_quoted_character, continuation_escape_sequence)]),
%        phrase(Shift, [s(Cs0, [])], [s(Cs, _)]),
%        next_state(Cs, Result, S0, S)
%    }.
%

open_token --> open_char.

close_token --> close_char.

open_list_token --> open_list_char.

close_list_token --> close_list_char.

open_curly_token --> open_curly_char.

close_curly_token --> close_curly_char.

head_tail_separator_token --> head_tail_separator_char.

comma_token --> comma_char.

end_token --> state(S0, S),  % This token is trouble.
    {   S0 = s(Cs0, Stack),
        (   Cs0 = [_] ->
            phrase(end_char, [s(Cs0, [])], [s(Cs, _)])
        ;   Cs0 = [_, C1|Cs1],
            % Cs = [C1|Cs1],
            member(Shift, [layout_char, end_line_comment_char]),
            phrase(Shift, [s([C1|Cs1], [])], [_]) ->
            phrase(end_char, [s(Cs0, [])], [s(Cs, _)])
        ),
        S = s(Cs, Stack)
    }.

end_char --> state(s(['.'|Cs], Stack), s(Cs, Stack)).

% char --> state(S0, S),
%     {   S0 = s(Cs0, Stack),
%         member(Shift, [graphic_char, alphanumeric_char, solo_char, layout_char,
%             meta_char]),
%         phrase(Shift, [s(Cs0, [])], [s(Cs, _)]),
%         S = s(Cs, Stack)
%     }.

graphic_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "#$&*+-./:<=>?@^~"),
        S = s(Cs, Stack)
    }.

alphanumeric_char --> alpha_char.
alphanumeric_char --> decimal_digit_char.

alpha_char --> underscore_char.
alpha_char --> letter_char.

letter_char --> capital_letter_char.
letter_char --> small_letter_char.

small_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "abcdefghijklmnopqrstuvwxyz"),
        S = s(Cs, Stack)
    }.

capital_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"),
        S = s(Cs, Stack)
    }.

decimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "0123456789"),
        S = s(Cs, Stack)
    }.

binary_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "01"),
        S = s(Cs, Stack)
    }.

octal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "01234567"),
        S = s(Cs, Stack)
    }.

hexadecimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "0123456789AaBbCcDdEeFf"),
        S = s(Cs, Stack)
    }.

underscore_char --> state(s(['_'|Cs], Stack), s(Cs, Stack)).

solo_char --> cut_char.
solo_char --> open_char.
solo_char --> close_char.
solo_char --> comma_char.
solo_char --> semicolon_char.
solo_char --> open_list_char.
solo_char --> close_list_char.
solo_char --> open_curly_char.
solo_char --> close_curly_char.
solo_char --> head_tail_separator_char.
solo_char --> end_line_comment_char.

cut_char --> state(s(['!'|Cs], Stack), s(Cs, Stack)).

open_char --> state(s(['('|Cs], Stack), s(Cs, Stack)).

close_char --> state(s([')'|Cs], Stack), s(Cs, Stack)).

comma_char --> state(s([','|Cs], Stack), s(Cs, Stack)).

semicolon_char --> state(s([';'|Cs], Stack), s(Cs, Stack)).

open_list_char --> state(s(['['|Cs], Stack), s(Cs, Stack)).

close_list_char --> state(s([']'|Cs], Stack), s(Cs, Stack)).

open_curly_char --> state(s(['{'|Cs], Stack), s(Cs, Stack)).

close_curly_char --> state(s(['}'|Cs], Stack), s(Cs, Stack)).

head_tail_separator_char --> state(s(['|'|Cs], Stack), s(Cs, Stack)).

end_line_comment_char --> state(s(['%'|Cs], Stack), s(Cs, Stack)).

layout_char --> space_char.
layout_char --> horizontal_tab_char.
layout_char --> new_line_char.

space_char --> state(s([' '|Cs], Stack), s(Cs, Stack)).

horizontal_tab_char --> state(s(['\t'|Cs], Stack), s(Cs, Stack)).

new_line_char --> state(s(['\n'|Cs], Stack), s(Cs, Stack)).

meta_char --> backslash_char.
meta_char --> single_quote_char.
meta_char --> double_quote_char.
meta_char --> back_quote_char.

backslash_char --> state(s(['\\'|Cs], Stack), s(Cs, Stack)).

single_quote_char --> state(s(['\''|Cs], Stack), s(Cs, Stack)).

double_quote_char --> state(s(['"'|Cs], Stack), s(Cs, Stack)).

back_quote_char --> state(s(['`'|Cs], Stack), s(Cs, Stack)).


append_([]) --> [].
append_([A|As]) --> [[A]], append_(As).

% /*
:- use_module(library(pio)).
:- use_module(library(format)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

check0 :-
    %phrase_from_file(seq(Ss), 'parser.pl'),
    phrase_from_file(seq(Ss), '/tmp/clpz.pl'),
    append(_, Cs0, Ss),
    write('checking...'), nl, nl,
    phrase(read_term, [s(Cs0, [])], [s(_, _)]),
    % append(Cs1, Cs, Cs0),
    % portray_clause(Cs1), nl,
    portray_clause(Result), nl.

check :-
    phrase_from_file(seq(Ss), 'parser.pl'),
    %phrase_from_file(seq(Ss), '/tmp/clpz.pl'),
    check(Ss).

check(Cs0) :-
    length(Ls, 16),
    append(Ls, _, Cs0),
    write(['checking...', Ls]), nl, nl,
    phrase(read_term, [s(Cs0, [])], [s(Cs, _)]),
    append(Cs1, Cs, Cs0),
    portray_clause(Cs1), nl,
    check(Cs).

% */
