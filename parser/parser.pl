:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(reif)).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

% ---- Parser

% state(S0, S): S0 = s(Input, Stack)


term --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(tokens, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [term(Result)|Stack])
    }.

tokens --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   \+ phrase(token, [s(Cs, [])], _)  % Bad.
        )
    }.
tokens -->
    token,
    tokens.

'@read_term' --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % Bug when parsing a float number.
        phrase((term, end), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [read_term(Result)|Stack])
    }.

token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [name, variable, integer, float_number,
            double_quoted_list, open, open_ct, close_, open_list, close_list,
            open_curly, close_curly, ht_sep, comma]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [token(Result)|Stack])
    }.

name --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(name_token, S1, [s(Cs, Result)])
        ;   phrase(name_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [name(Result)|Stack])
    }.

variable --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(variable_token, S1, [s(Cs, Result)])
        ;   phrase(variable_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [variable(Result)|Stack])
    }.

integer --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(integer_token, S1, [s(Cs, Result)])
        ;   phrase(integer_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [integer(Result)|Stack])
    }.

float_number --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(float_number_token, S1, [s(Cs, Result)])
        ;   phrase(float_number_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [float_number(Result)|Stack])
    }.

double_quoted_list --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(double_quoted_list_token, S1, [s(Cs, Result)])
        ;   phrase(double_quoted_list_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [double_quoted_list(Result)|Stack])
    }.

open --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((layout_text_sequence, open_token), [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [open(Result)|Stack])
    }.

open_ct --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(open_token, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [open_ct(Result)|Stack])
    }.

close_ --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_token, S1, [s(Cs, Result)])
        ;   phrase(close_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [close(Result)|Stack])
    }.

open_list --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(open_list_token, S1, [s(Cs, Result)])
        ;   phrase(open_list_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [open_list(Result)|Stack])
    }.

close_list --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_list_token, S1, [s(Cs, Result)])
        ;   phrase(close_list_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [close_list(Result)|Stack])
    }.

open_curly --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(open_curly_token, S1, [s(Cs, Result)])
        ;   phrase(open_curly_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [open_curly(Result)|Stack])
    }.

close_curly --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_curly_token, S1, [s(Cs, Result)])
        ;   phrase(close_curly_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [close_curly(Result)|Stack])
    }.

ht_sep --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(head_tail_separator_token, S1, [s(Cs, Result)])
        ;   phrase(head_tail_separator_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [ht_sep(Result)|Stack])
    }.

comma --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(comma_token, S1, [s(Cs, Result)])
        ;   phrase(comma_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [comma(Result)|Stack])
    }.

end --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(end_token, S1, [s(Cs, Result)])
        ;   phrase(end_token, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [end(Result)|Stack])
    }.

layout_text_sequence --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((layout_text, layout_texts), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [layout_text_sequence(Result)|Stack])
    }.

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

layout_text --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [layout_char, comment]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [layout_text(Result)|Stack])
    }.

comment --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [single_line_comment, bracketed_comment]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [comment(Result)|Stack])
    }.

single_line_comment --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % phrase((end_line_comment_char, chars), [s(Cs0, [])], S1),
        phrase((end_line_comment_char, comment_text_),
            [s(Cs0, [])], S1),
        (   phrase(new_line_char, S1, [s(Cs, Result)]) -> true
        ;   S1 = [s(Cs, Result)]  % New
        ),
        S = s(Cs, [single_line_comment(Result)|Stack])
    }.

comment_text_ --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true  % New
        ;   Cs = ['\n'|_]
        )
    }.
comment_text_ --> state(S0, S),
    {   S0 = s([C|Cs], Stack0),
        dif(C, '\n'),
        (   Stack0 = [comment_text(Ts)|Stack1] ->
            Stack = [comment_text([C|Ts])|Stack1]
        ;   Stack = [comment_text([C])|Stack0]
        ),
        S = s(Cs, Stack)
    },
    comment_text_.

bracketed_comment --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % phrase((comment_open, chars, comment_close), [s(Cs0, [])], [s(Cs, Result)]),
        phrase((comment_open, comment_text12, comment_close), [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [bracketed_comment(Result)|Stack])
    }.

comment_text12 --> state(S),
    { S = s(['*', '/'|_], _) }.
comment_text12 --> state(S0, S),
    {   S0 = s(Cs0, Stack0),
        (   Cs0 = [] -> false
        ;   Cs0 = [_] -> false
        ;   Cs0 = [C0, C1|Cs1] ->
            dif([C0, C1], "*/"),
            Cs = [C1|Cs1],
            (   Stack0 = [comment_text(Ts)|Stack1] ->
                Stack = [comment_text([C0|Ts])|Stack1]
            ;   Stack = [comment_text([C0])|Stack0]
            )
        ),
        S = s(Cs, Stack)
    },
    comment_text12.

comment_open --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((comment_1_char, comment_2_char), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [comment_open(Result)|Stack])
    }.

comment_close --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((comment_2_char, comment_1_char), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [comment_close(Result)|Stack])
    }.

comment_1_char --> state(S0, S),
    {   S0 = s(['/'|Cs], Stack),
        S = s(Cs, [comment_1_char('/')|Stack])
    }.

comment_2_char --> state(S0, S),
    {   S0 = s(['*'|Cs], Stack),
        S = s(Cs, [comment_2_char('*')|Stack])
    }.

name_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [letter_digit_token, graphic_token, quoted_token,
            semicolon_token, cut_token]),
        phrase(Shift, [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [name_token(Result)|Stack])
    }.

letter_digit_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((small_letter_char, alphanumeric_chars), [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [letter_digit_token(Result)|Stack])
    }.

graphic_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((graphic_token_char, graphic_token_chars), [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [graphic_token(Result)|Stack])
    }.

graphic_token_chars --> state(S),
    {   S = s(Cs, Stack),
        (   Cs = [] ->
            (   Stack = [] -> true
            ;   Stack = [H] ->
                % New.
                dif(H, graphic_token_char([graphic_char('.')]))
            ;   true
            )
        ;   Cs = [C|_] ->
            % Greedy.
            maplist(dif(C), "\\#$&*+-./:<=>?@^~"),
            (   Stack = [] -> true
            ;   Stack = [graphic_token_char([graphic_char('.')])] ->
                maplist(dif(C), " \t\n%")
            ;   true
            )
        )
    }.
graphic_token_chars -->
    graphic_token_char,
    graphic_token_chars.

graphic_token_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [graphic_char, backslash_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [graphic_token_char(Result)|Stack])
    }.

quoted_token --> state(S0, S),
    % Error with: Cs = "'\''", but correct with: Cs = ['\'', '\\', '\'', '\']
    {   S0 = s(Cs0, Stack),
        % phrase((single_quote_char, single_quoted_items, single_quote_char),
        %    [s(Cs0, [])], [s(Cs, Result)]),
        phrase(single_quote_char, [s(Cs0, [])], S1),
        (   phrase(single_quoted_items, S1, S2) -> true
        ;   S2 = S1
        ),
        phrase(single_quote_char, S2, [s(Cs, Result)]),
        S = s(Cs, [quoted_token(Result)|Stack])
    }.

single_quoted_items --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   \+ phrase(single_quoted_item, [S], _) -> true  % Bad.
        )
    }.
single_quoted_items -->
    single_quoted_item,
    single_quoted_items.

single_quoted_item --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [single_quoted_character, continuation_escape_sequence]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [single_quoted_item(Result)|Stack])
    }.

continuation_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((backslash_char, new_line_char), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [continuation_escape_sequence(Result)|Stack])
    }.

semicolon_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(semicolon_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [semicolon_token(Result)|Stack])
    }.

cut_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(cut_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [cut_token(Result)|Stack])
    }.

single_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [non_quote_char, (single_quote_char, single_quote_char),
            double_quote_char, back_quote_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [single_quoted_character(Result)|Stack])
    }.

double_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [non_quote_char, single_quote_char,
            (double_quote_char, double_quote_char), back_quote_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [double_quoted_character(Result)|Stack])
    }.

back_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [non_quote_char, single_quote_char, double_quote_char,
            (back_quote_char, back_quote_char)]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [back_quoted_character(Result)|Stack])
    }.

non_quote_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [graphic_char, alphanumeric_char, solo_char, space_char,
            meta_escape_sequence, control_escape_sequence,
            octal_escape_sequence, hexadecimal_escape_sequence]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [non_quote_char(Result)|Stack])
    }.

meta_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((backslash_char, meta_char), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [meta_escape_sequence(Result)|Stack])
    }.

control_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((backslash_char, symbolic_control_char), [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [control_escape_sequence(Result)|Stack])
    }.

symbolic_control_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [symbolic_alert_char, symbolic_backspace_char,
            symbolic_carriage_return_char, symbolic_form_feed_char,
            symbolic_horizontal_tab_char, symbolic_new_line_char,
            symbolic_vertical_tab_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [symbolic_control_char(Result)|Stack])
    }.

symbolic_alert_char --> state(S0, S),
    {   S0 = s(['\a'|Cs], Stack),
        S = s(Cs, [symbolic_alert_char('\a')|Stack])
    }.

symbolic_backspace_char --> state(S0, S),
    {   S0 = s(['\b'|Cs], Stack),
        S = s(Cs, [symbolic_backspace_char('\b')|Stack])
    }.

symbolic_carriage_return_char --> state(S0, S),
    {   S0 = s(['\r'|Cs], Stack),
        S = s(Cs, [symbolic_carriage_return_char('\r')|Stack])
    }.

symbolic_form_feed_char --> state(S0, S),
    {   S0 = s(['\f'|Cs], Stack),
        S = s(Cs, [symbolic_form_feed_char('\f')|Stack])
    }.

symbolic_horizontal_tab_char --> state(S0, S),
    {   S0 = s(['\t'|Cs], Stack),
        S = s(Cs, [symbolic_horizontal_tab_char('\t')|Stack])
    }.

symbolic_new_line_char --> state(S0, S),
    {   S0 = s(['\n'|Cs], Stack),
        S = s(Cs, [symbolic_new_line_char('\n')|Stack])
    }.

symbolic_vertical_tab_char --> state(S0, S),
    {   S0 = s(['\v'|Cs], Stack),
        S = s(Cs, [symbolic_vertical_tab_char('\v')|Stack])
    }.

octal_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((backslash_char, octal_digit_char, octal_digit_chars, backslash_char), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [octal_escape_sequence(Result)|Stack])
    }.

hexadecimal_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((backslash_char, symbolic_hexadecimal_char, hexadecimal_digit_char, hexadecimal_digit_chars, backslash_char), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [hexadecimal_escape_sequence(Result)|Stack])
    }.

symbolic_hexadecimal_char --> state(S0, S),
    {   S0 = s(['x'|Cs], Stack),
        S = s(Cs, [symbolic_hexadecimal_char('x')|Stack])
    }.

variable_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [anonymous_variable, named_variable]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [variable_token(Result)|Stack])
    }.

anonymous_variable --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(variable_indicator_char, [s(Cs0, [])], [s(Cs, Result)]),
        (   Cs = [C|_] ->
            maplist(dif(C),
                "_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        ;   true
        ),
        S = s(Cs, [anonymous_variable(Result)|Stack])
    }.

named_variable --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   phrase(variable_indicator_char, [s(Cs0, [])], S1),
            phrase(alphanumeric_char, S1, S2),
            phrase(alphanumeric_chars, S2, S3) %-> true
        ;   phrase(capital_letter_char, [s(Cs0, [])], S1),
            phrase(alphanumeric_chars, S1, S2) , S3 = S2
        ),
        S3 = [s(Cs, Result)],
        S = s(Cs, [named_variable(Result)|Stack])
    }.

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

variable_indicator_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(underscore_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [variable_indicator_char(Result)|Stack])
    }.

integer_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [integer_constant, character_code_constant,
            binary_constant, octal_constant, hexadecimal_constant]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [integer_token(Result)|Stack])
    }.

integer_constant --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((decimal_digit_char, decimal_digit_chars),
            [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [integer_constant(Result)|Stack])
    }.

character_code_constant --> state(S0, S),
    {   S0 = s(['0'|Cs0], Stack),
        phrase((single_quote_char, single_quoted_character), [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [character_code_constant(['0'|Result])|Stack])
    }.

binary_constant --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % phrase(binary_constant_indicator, [s(Cs0, [])], S1),
        % phrase(binary_digit_char, S1, S2),
        % phrase(binary_digit_chars, S2, [s(Cs, Result)]),
        phrase((binary_constant_indicator, binary_digit_char, binary_digit_chars), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [binary_constant(Result)|Stack])
    }.

binary_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "01")
        )
    }.
binary_digit_chars -->
    binary_digit_char,
    binary_digit_chars.

binary_constant_indicator --> state(S0, S),
    {   S0 = s(['0', 'b'|Cs], Stack),
        S = s(Cs, [binary_constant_indicator("0b")|Stack])
    }.

octal_constant --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % phrase(octal_constant_indicator, [s(Cs0, [])], S1),
        % phrase(octal_digit_char, S1, S2),
        % phrase(octal_digit_chars, S2, [s(Cs, Result)]),
        phrase((octal_constant_indicator, octal_digit_char, octal_digit_chars),
            [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [octal_constant(Result)|Stack])
    }.

octal_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "01234567")
        )
    }.
octal_digit_chars -->
    octal_digit_char,
    octal_digit_chars.

octal_constant_indicator --> state(S0, S),
    {   S0 = s(['0', 'o'|Cs], Stack),
        S = s(Cs, [octal_constant_indicator("0o")|Stack])
    }.

hexadecimal_constant --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % phrase(hexadecimal_constant_indicator, [s(Cs0, [])], S1),
        % phrase(hexadecimal_digit_char, S1, S2),
        % phrase(hexadecimal_digit_chars, S2, [s(Cs, Result)]),
        phrase((hexadecimal_constant_indicator, hexadecimal_digit_char, hexadecimal_digit_chars), [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [hexadecimal_constant(Result)|Stack])
    }.

hexadecimal_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "012345678AaBbCcDdEeFf")
        )
    }.
hexadecimal_digit_chars -->
    hexadecimal_digit_char,
    hexadecimal_digit_chars.

hexadecimal_constant_indicator --> state(S0, S),
    {   S0 = s(['0', 'x'|Cs], Stack),
        S = s(Cs, [hexadecimal_constant_indicator("0x")|Stack])
    }.

float_number_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(integer_constant, [s(Cs0, [])], S1),
        phrase(fraction, S1, S2),
        (   phrase(exponent, S2, S3) -> true
        ;   S3 = S2
        ),
        S3 = s(Cs, Result),
        S = s(Cs, [float_number_token(Result)|Stack])
    }.

fraction --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % phrase(decimal_point_char, [s(Cs0, [])], S1),
        % phrase(decimal_digit_char, S1, S2),
        % phrase(decimal_digit_chars, S2, [s(Cs, Result)]),
        phrase((decimal_point_char, decimal_digit_char, decimal_digit_chars),
            [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [fraction(Result)|Stack])
    }.

decimal_digit_chars --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "0123456789")
        )
    }.
decimal_digit_chars -->
    decimal_digit_char,
    decimal_digit_chars.

exponent --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        % phrase(exponent_char, [s(Cs0, [])], S1),
        % phrase(sign, S1, S2),
        % phrase(integer_constant, S2, [s(Cs, Result)]),
        phrase((exponent_char, sign, integer_constant), [s(Cs0, [])],
            [s(Cs, Result)]),
        S = s(Cs, [exponent(Result)|Stack])
    }.

sign --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        (   member(Shift, [negative_sign_char, positive_sign_char]),
            phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]) ->
            S = s(Cs, [sign(Result)|Stack])
        ;   S = S0  % No sign.
        )
    }.

positive_sign_char --> state(S0, S),
    {   S0 = s(['+'|Cs], Stack),
        S = s(Cs, [positive_sign_char('+')|Stack])
    }.

negative_sign_char --> state(S0, S),
    {   S0 = s(['-'|Cs], Stack),
        S = s(Cs, [negative_sign_char('-')|Stack])
    }.

decimal_point_char --> state(S0, S),
    {   S0 = s(['.'|Cs], Stack),
        S = s(Cs, [decimal_point_char('.')|Stack])
    }.

exponent_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "Ee"),
        S = s(Cs, [exponent_char(C)|Stack])
    }.

double_quoted_list_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((double_quote_char, double_quoted_items, double_quote_char),
            [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [double_quoted_list_token(Result)|Stack])
    }.

double_quoted_items --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   Cs = ['"'|_] -> true
        )
    }.
double_quoted_items -->
    double_quoted_item,
    double_quoted_items.

double_quoted_item --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [double_quoted_character, continuation_escape_sequence]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [double_quoted_item(Result)|Stack])
    }.
/*
back_quoted_string --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase((back_quoted_char, back_quoted_items, back_quoted_char),
            [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [back_quoted_string(Result)|Stack])
    }.

back_quoted_items --> state(S),
    {   S = s(Cs, Stack),
        (   Cs = [] -> true
        ;   Cs = ['`'|_] -> true
        )
    }.
back_quoted_items -->
    back_quoted_item,
    back_quoted_items.

back_quoted_item --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [back_quoted_character, continuation_escape_sequence)]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [back_quoted_item(Result)|Stack])
    }.
% */

open_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(open_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [open_token(Result)|Stack])
    }.

close_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(close_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [close_token(Result)|Stack])
    }.

open_list_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(open_list_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [open_list_token(Result)|Stack])
    }.

close_list_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(close_list_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [close_list_token(Result)|Stack])
    }.

open_curly_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(open_curly_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [open_curly_token(Result)|Stack])
    }.

close_curly_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(close_curly_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [close_curly_token(Result)|Stack])
    }.

head_tail_separator_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(head_tail_separator_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [head_tail_separator_token(Result)|Stack])
    }.

comma_token --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        phrase(comma_char, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [comma_token(Result)|Stack])
    }.

end_token --> state(S0, S),  % This token is trouble.
    {   S0 = s(Cs0, Stack),
        (   Cs0 = [C] ->
            phrase(end_char, [s([C], [])], [s(Cs, Result)])
        ;   Cs0 = [_|Cs1],
            Cs1 = [_|_],
            member(Shift, [layout_char, end_line_comment_char]),
            phrase(Shift, [s(Cs1, [])], [_]) ->
            phrase(end_char, [s(Cs0, [])], [s(Cs, Result)])
        ),
        S = s(Cs, [end_token(Result)|Stack])
    }.

end_char --> state(S0, S),
    {   S0 = s(['.'|Cs], Stack),
        S = s(Cs, [end_char(".")|Stack])
    }.

char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [graphic_char, alphanumeric_char, solo_char, layout_char,
            meta_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [char(Result)|Stack])
    }.

graphic_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "#$&*+-./:<=>?@^~"),
        S = s(Cs, [graphic_char(C)|Stack])
    }.

alphanumeric_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [alpha_char, decimal_digit_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [alphanumeric_char(Result)|Stack])
    }.

alpha_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [underscore_char, letter_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [alpha_char(Result)|Stack])
    }.

letter_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [capital_letter_char, small_letter_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [letter_char(Result)|Stack])
    }.

small_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "abcdefghijklmnopqrstuvwxyz"),
        S = s(Cs, [small_letter_char(C)|Stack])
    }.

capital_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"),
        S = s(Cs, [capital_letter_char(C)|Stack])
    }.

decimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "0123456789"),
        S = s(Cs, [decimal_digit_char(C)|Stack])
    }.

binary_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "01"),
        S = s(Cs, [binary_digit_char(C)|Stack])
    }.

octal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "01234567"),
        S = s(Cs, [octal_digit_char(C)|Stack])
    }.

hexadecimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Stack),
        member(C, "012345678AaBbCcDdEeFf"),
        S = s(Cs, [hexadecimal_digit_char(C)|Stack])
    }.

underscore_char --> state(S0, S),
    {   S0 = s(['_'|Cs], Stack),
        S = s(Cs, [underscore_char('_')|Stack])
    }.

solo_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [cut_char, open_char, close_char, comma_char,
            semicolon_char, open_list_char, close_list_char, open_curly_char,
            close_curly_char, head_tail_separator_char, end_line_comment_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [solo_char(Result)|Stack])
    }.

cut_char --> state(S0, S),
    {   S0 = s(['!'|Cs], Stack),
        S = s(Cs, [cut_char('!')|Stack])
    }.

open_char --> state(S0, S),
    {   S0 = s(['('|Cs], Stack),
        S = s(Cs, [open_char('(')|Stack])
    }.

close_char --> state(S0, S),
    {   S0 = s([')'|Cs], Stack),
        S = s(Cs, [close_char(')')|Stack])
    }.

comma_char --> state(S0, S),
    {   S0 = s([','|Cs], Stack),
        S = s(Cs, [comma_char(',')|Stack])
    }.

semicolon_char --> state(S0, S),
    {   S0 = s([';'|Cs], Stack),
        S = s(Cs, [semicolon_char(';')|Stack])
    }.

open_list_char --> state(S0, S),
    {   S0 = s(['['|Cs], Stack),
        S = s(Cs, [open_list_char('[')|Stack])
    }.

close_list_char --> state(S0, S),
    {   S0 = s([']'|Cs], Stack),
        S = s(Cs, [close_list_char(']')|Stack])
    }.

open_curly_char --> state(S0, S),
    {   S0 = s(['{'|Cs], Stack),
        S = s(Cs, [open_curly_char('{')|Stack])
    }.

close_curly_char --> state(S0, S),
    {   S0 = s(['}'|Cs], Stack),
        S = s(Cs, [close_curly_char('}')|Stack])
    }.

head_tail_separator_char --> state(S0, S),
    {   S0 = s(['|'|Cs], Stack),
        S = s(Cs, [head_tail_separator_char('|')|Stack])
    }.

end_line_comment_char --> state(S0, S),
    {   S0 = s(['%'|Cs], Stack),
        S = s(Cs, [end_line_comment_char('%')|Stack])
    }.

layout_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [space_char, horizontal_tab_char, new_line_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [layout_char(Result)|Stack])
    }.

space_char --> state(S0, S),
    {   S0 = s([' '|Cs], Stack),
        S = s(Cs, [space_char(' ')|Stack])
    }.

horizontal_tab_char --> state(S0, S),
    {   S0 = s(['\t'|Cs], Stack),
        S = s(Cs, [horizontal_tab_char('\t')|Stack])
    }.

new_line_char --> state(S0, S),
    {   S0 = s(['\n'|Cs], Stack),
        S = s(Cs, [new_line_char('\n')|Stack])
    }.

meta_char --> state(S0, S),
    {   S0 = s(Cs0, Stack),
        member(Shift, [backslash_char, single_quote_char, double_quote_char,
            back_quote_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result)]),
        S = s(Cs, [meta_char(Result)|Stack])
    }.

backslash_char --> state(S0, S),
    {   S0 = s(['\\'|Cs], Stack),
        S = s(Cs, [backslash_char('\\')|Stack])
    }.

single_quote_char --> state(S0, S),
    {   S0 = s(['\''|Cs], Stack),
        S = s(Cs, [single_quote_char('\'')|Stack])
    }.

double_quote_char --> state(S0, S),
    {   S0 = s(['"'|Cs], Stack),
        S = s(Cs, [double_quote_char('"')|Stack])
    }.

back_quote_char --> state(S0, S),
    {   S0 = s(['`'|Cs], Stack),
        S = s(Cs, [back_quote_char('`')|Stack])
    }.

:- use_module(library(pio)).
:- use_module(library(format)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

check0 :-
    %phrase_from_file(seq(Ss), 'parser.pl'),
    phrase_from_file(seq(Ss), '/tmp/clpz.pl'),
    append(_, Cs0, Ss),
    write('checking...'), nl, nl,
    phrase('@read_term', [s(Cs0, [])], [s(Cs, Result)]),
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
    maplist(put_char, "checking: "),
    maplist(put_char, Ls), nl,
    phrase('@read_term', [s(Cs0, [])], [s(Cs, Result)]),
    % append(Cs1, Cs, Cs0),
    % portray_clause(Cs1), nl,
    portray_clause(Result), nl,
    check(Cs).
