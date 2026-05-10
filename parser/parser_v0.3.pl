:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(reif)).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

last([L0|Ls], L) :-
    last_(Ls, L0, L).

last_([], L, L).
last_([L0|Ls], _, L) :-
    last_(Ls, L0, L).

tail([], T, T).
tail([L|Ls], [L|Ms], T) :-
    tail(Ls, Ms, T).

insert(Cs, Ms-U, S0, S) :-
    S0 = s(_, Stack0),
    (   Stack0 = [] ->
        S = s(Cs, Ms-U)
    ;   Stack0 = Ls-T0 ->
        T0 = Ms,
        S = s(Cs, Ls-U)
    ).

next_state(Cs, Result, S0, S) :-
    S0 = s(_, Stack0),
    (   Stack0 = [] ->
        Ls = [Result|T]
    ;   Stack0 = Ls-T0 ->
        T0 = [Result|T]
    ),
    S = s(Cs, Ls-T).


specifier(fixedness(Fix)) :- fixedness(Fix).
specifier(delimiter).
specifier(term).
specifier(lterm).
specifier(neg_sign).

fixedness(xfx).
fixedness(xfy).
fixedness(yfx).
fixedness(xf).
fixedness(yf).
fixedness(fx).
fixedness(fy).

fixity(pre).
fixity(inf).
fixity(post).

constant(atom(_)).
%constant(char(_)).
constant(emptylist).
constant(integer(_)).
constant(rational(_)).
constant(float(_)).
constant(string(_)).

term(atomic(_)).
term(variable(_)).
term(compound(_)).

atomic(number(_)).
atomic(atom(_)).

variable(anonymous).
variable(named(_)).

compound([atom(_), open_ct|[_|[close]]]).

token(name(_)). % atom
token(variable(_)). % anonymous_variable, named_variable
token(integer(_)).
token(float_number(_)).
token(double_quoted_list(_)).
token(open).
token(open_ct).
token(close).
token(open_list).
token(close_list).
token(open_curly).
token(close_curly).
token(ht_sep).
token(comma).

token_type(term(_)).
token_type(open).
token_type(open_ct).
token_type(open_list).
token_type(open_curly).
token_type(head_tail_separator).
token_type(comma).
token_type(close).
token_type(close_list).
token_type(close_curly).
token_type(end).

token_desc(_).

% ---- Parser

% state(S0, S): S0 = s(Input, Ls0-T0)


term --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(tokens, [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

tokens --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   \+ phrase(token, [s(Cs, [])], _)  % Bad.
        ),
        $(   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
tokens -->
    token,
    tokens.

read_term --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((term, end), [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

token --> state(S0, S),
    {   S0 = s(Cs0, Stack0),
        member(Shift, [name, variable, integer, float_number,
            double_quoted_list, open, open_ct, close, open_list, close_list,
            open_curly, close_curly, ht_sep, comma]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R1-T)]),
        (   Stack0 = [] ->
            S = s(Cs, R1-T)
        ;   Stack0 = Ls-T0 ->
            T0 = R1,
            S = s(Cs, Ls-T)
        )
        %next_state(Cs, Result, S0, S)
    }.

name --> state(S0, S),
    {   S0 = s(Cs0, Stack0),
        (   $phrase(layout_text_sequence, [s(Cs0, [])], [s(Cs1, [R1]-[])]) ->
            phrase(name_token, [s(Cs1, [])], [s(Cs, [R]-E)]),
            (   Stack0 = [] ->
                E = [],
                S = s(Cs, [R1, name(R)|T]-T)
            ;   Stack0 = Ls0-T0 ->
                E = a
            )
        ;   $phrase(name_token, [s(Cs0, [])], [s(Cs, [Result]-[])]),
            next_state(Cs, name(Result), S0, S)
        )
    }.

variable --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(variable_token, S1, [s(Cs, Result-[])])
        ;   phrase(variable_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, variable(Result), S0, S)
    }.

integer --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(integer_token, S1, [s(Cs, Result-[])])
        ;   phrase(integer_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, integer(Result), S0, S)
    }.

float_number --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(float_number_token, S1, [s(Cs, Result-[])])
        ;   phrase(float_number_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, float_number(Result), S0, S)
    }.

double_quoted_list --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(double_quoted_list_token, S1, [s(Cs, Result-[])])
        ;   phrase(double_quoted_list_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, double_quoted_list(Result), S0, S)
    }.

open --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((layout_text_sequence, open_token), [s(Cs0, [])],
            [s(Cs, _-[])]),
        next_state(Cs, open, S0, S)
    }.

open_ct --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(open_token, [s(Cs0, [])], [s(Cs, _-[])]),
        next_state(Cs, open_ct, S0, S)
    }.

close --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_token, S1, [s(Cs, Result-[])])
        ;   phrase(close_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, close, S0, S)
    }.

open_list --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(open_list_token, S1, [s(Cs, Result-[])])
        ;   phrase(open_list_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, open_list, S0, S)
    }.

close_list --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_list_token, S1, [s(Cs, Result-[])])
        ;   phrase(close_list_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, close_list, S0, S)
    }.

open_curly --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(open_curly_token, S1, [s(Cs, Result-[])])
        ;   phrase(open_curly_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, open_curly, S0, S)
    }.

close_curly --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(close_curly_token, S1, [s(Cs, Result-[])])
        ;   phrase(close_curly_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, close_curly, S0, S)
    }.

ht_sep --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(head_tail_separator_token, S1, [s(Cs, Result-[])])
        ;   phrase(head_tail_separator_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, ht_sep, S0, S)
    }.

comma --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(comma_token, S1, [s(Cs, Result-[])])
        ;   phrase(comma_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, comma, S0, S)
    }.

end --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(layout_text_sequence, [s(Cs0, [])], S1) ->
            phrase(end_token, S1, [s(Cs, Result-[])])
        ;   phrase(end_token, [s(Cs0, [])], [s(Cs, Result-[])])
        ),
        next_state(Cs, end, S0, S)
    }.

layout_text_sequence --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((layout_text, layout_texts), [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, layout_text_sequence(Result), S0, S)
    }.

layout_texts --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   Cs = [C] -> maplist(dif(C), " \t\n%")
        ;   Cs = [C0, C1|_] ->
            maplist(dif(C0), " \t\n%"),
            % maplist(dif(C1), " \t\n"),
            dif([C0, C1], "/*")
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
layout_texts -->
    layout_text,
    layout_texts.

layout_text --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [layout_char, comment]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, layout_text(Result), S0, S)
    }.

comment --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [single_line_comment, bracketed_comment]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, comment(Result), S0, S)
    }.

single_line_comment --> state(S0, S),
    {   S0 = s(Cs0, _),
        % phrase((end_line_comment_char, chars), [s(Cs0, [])], S1),
        phrase((end_line_comment_char, comment_text_),
            [s(Cs0, [])], S1),
        (   phrase(new_line_char, S1, [s(Cs, Result-[])]) -> true
        ;   S1 = [s(Cs, Result-[])]  % New
        ),
        next_state(Cs, single_line_comment(Result), S0, S)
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
    {   S0 = s(Cs0, _),
        % phrase((comment_open, chars, comment_close), [s(Cs0, [])], [s(Cs, Result-[])]),
        phrase((comment_open, comment_text12, comment_close), [s(Cs0, [])],
            [s(Cs, Result-[])]),
        next_state(Cs, bracketed_comment(Result), S0, S)
    }.

% FIXME
comment_text12 --> state(S),
    { S = s(['*', '/'|_], _) }.
comment_text12 --> state(S0, S),
    {   S0 = s(Cs0, Stack0),
        (   Cs0 = [] -> false
        ;   Cs0 = [_] -> false
        ;   Cs0 = [C0, C1|Cs1] ->
            dif([C0, C1], ['*', '/']),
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
    {   S0 = s(Cs0, _),
        phrase((comment_1_char, comment_2_char), [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

comment_close --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((comment_2_char, comment_1_char), [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

comment_1_char --> state(S0, S),
    {   S0 = s(['/'|Cs], _),
        next_state(Cs, '/', S0, S)
    }.

comment_2_char --> state(S0, S),
    {   S0 = s(['*'|Cs], _),
        next_state(Cs, '*', S0, S)
    }.

name_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [letter_digit_token, graphic_token, quoted_token,
            semicolon_token, cut_token]),
        phrase(Shift, [s(Cs0, [])],
            [s(Cs, R-U)]),
        % R = [R_],
        % next_state(Cs, R_, S0, S)
        insert(Cs, R-U, S0, S)
    }.

letter_digit_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((small_letter_char, alphanumeric_chars), [s(Cs0, [])],
            [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

graphic_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((graphic_token_char, graphic_token_chars), [s(Cs0, [])],
            [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

graphic_token_chars --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] ->
            (   Stack0 = [] -> true
            ;   Stack0 = [H] ->
                % New.
                % dif(H, graphic_token_char([graphic_char('.')]))
                dif(H, '.')
            ;   true
            )
        ;   Cs = [C|_] ->
            % Greedy.
            maplist(dif(C), "\\#$&*+-./:<=>?@^~"),
            (   Stack0 = [] -> true
            % ;   Stack0 = [graphic_token_char([graphic_char('.')])] ->
            ;   Stack0 = "." ->
                maplist(dif(C), " \t\n%")
            ;   true
            )
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
graphic_token_chars -->
    graphic_token_char,
    graphic_token_chars.

graphic_token_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [graphic_char, backslash_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

quoted_token --> state(S0, S),
    % Error with: Cs = "'\''", but correct with: Cs = ['\'', '\\', '\'', '\']
    {   S0 = s(Cs0, _),
        % phrase((single_quote_char, single_quoted_items, single_quote_char),
        %    [s(Cs0, [])], [s(Cs, Result-[])]),
        phrase(single_quote_char, [s(Cs0, [])], S1),
        (   phrase(single_quoted_items, S1, S2) -> true
        ;   S2 = S1
        ),
        phrase(single_quote_char, S2, [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

single_quoted_items --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   \+ phrase(single_quoted_item, [S], _) -> true  % Bad.
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
single_quoted_items -->
    single_quoted_item,
    single_quoted_items.

single_quoted_item --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [single_quoted_character, continuation_escape_sequence]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

continuation_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((backslash_char, new_line_char), [s(Cs0, [])],
            [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

semicolon_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(semicolon_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

cut_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(cut_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

single_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [non_quote_char, (single_quote_char, single_quote_char),
            double_quote_char, back_quote_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

double_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [non_quote_char, single_quote_char,
            (double_quote_char, double_quote_char), back_quote_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

back_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [non_quote_char, single_quote_char, double_quote_char,
            (back_quote_char, back_quote_char)]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

non_quote_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [graphic_char, alphanumeric_char, solo_char, space_char,
            meta_escape_sequence, control_escape_sequence,
            octal_escape_sequence, hexadecimal_escape_sequence]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

meta_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((backslash_char, meta_char), [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

control_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((backslash_char, symbolic_control_char), [s(Cs0, [])],
            [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

symbolic_control_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [symbolic_alert_char, symbolic_backspace_char,
            symbolic_carriage_return_char, symbolic_form_feed_char,
            symbolic_horizontal_tab_char, symbolic_new_line_char,
            symbolic_vertical_tab_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

symbolic_alert_char --> state(S0, S),
    {   S0 = s(['\a'|Cs], _),
        next_state(Cs, '\a', S0, S)
    }.

symbolic_backspace_char --> state(S0, S),
    {   S0 = s(['\b'|Cs], _),
        next_state(Cs, '\b', S0, S)
    }.

symbolic_carriage_return_char --> state(S0, S),
    {   S0 = s(['\r'|Cs], _),
        next_state(Cs, '\r', S0, S)
    }.

symbolic_form_feed_char --> state(S0, S),
    {   S0 = s(['\f'|Cs], _),
        next_state(Cs, '\f', S0, S)
    }.

symbolic_horizontal_tab_char --> state(S0, S),
    {   S0 = s(['\t'|Cs], _),
        next_state(Cs, '\t', S0, S)
    }.

symbolic_new_line_char --> state(S0, S),
    {   S0 = s(['\n'|Cs], _),
        next_state(Cs, '\n', S0, S)
    }.

symbolic_vertical_tab_char --> state(S0, S),
    {   S0 = s(['\v'|Cs], _),
        next_state(Cs, '\v', S0, S)
    }.

octal_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((backslash_char, octal_digit_char, octal_digit_chars, backslash_char), [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

hexadecimal_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((backslash_char, symbolic_hexadecimal_char, hexadecimal_digit_char, hexadecimal_digit_chars, backslash_char), [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

symbolic_hexadecimal_char --> state(S0, S),
    {   S0 = s(['x'|Cs], _),
        next_state(Cs, 'x', S0, S)
    }.

variable_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [anonymous_variable, named_variable]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, [Result]-[])]),
        next_state(Cs, Result, S0, S)
    }.

anonymous_variable --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(variable_indicator_char, [s(Cs0, [])], [s(Cs, _-[])]),
        (   Cs = [C|_] ->
            maplist(dif(C),
                "_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        ;   true
        ),
        next_state(Cs, anonymous_variable, S0, S)
    }.

named_variable --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   phrase(variable_indicator_char, [s(Cs0, [])], S1),
            phrase(alphanumeric_char, S1, S2),
            phrase(alphanumeric_chars, S2, S3) %-> true
        ;   phrase(capital_letter_char, [s(Cs0, [])], S1),
            phrase(alphanumeric_chars, S1, S2) , S3 = S2
        ),
        S3 = [s(Cs, Result-[])],
        next_state(Cs, named_variable(Result), S0, S)
    }.

alphanumeric_chars --> state(S0, S),  % Nothing is allowed.
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   Cs = [C|_] ->  % Not nice.
            maplist(dif(C),
                "_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
alphanumeric_chars -->
    alphanumeric_char,
    alphanumeric_chars.

variable_indicator_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(underscore_char, [s(Cs0, [])], [s(Cs, [Result]-[])]),
        next_state(Cs, Result, S0, S)
    }.

integer_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        % member(Shift, [integer_constant, character_code_constant,
        %     binary_constant, octal_constant, hexadecimal_constant]),
        member(Shift, [character_code_constant, binary_constant,
            octal_constant, hexadecimal_constant, integer_constant]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, [Result0]-[])]) ->
        Result0 =.. [_, Result1],
        number_chars(Result, Result1),
        next_state(Cs, Result, S0, S)
    }.

integer_constant --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((decimal_digit_char, decimal_digit_chars),
            [s(Cs0, [])], [s(Cs, Result0-[])]),
        Result = integer_constant(Result0),
        next_state(Cs, Result, S0, S)
    }.

character_code_constant --> state(S0, S),
    {   S0 = s(['0'|Cs0], _0),
        phrase((single_quote_char, single_quoted_character), [s(Cs0, [])],
            [s(Cs, Result0-[])]),
        Result = character_code_constant(['0'|Result0]),
        next_state(Cs, Result, S0, S)
    }.

binary_constant --> state(S0, S),
    {   S0 = s(Cs0, _),
        % phrase(binary_constant_indicator, [s(Cs0, [])], S1),
        % phrase(binary_digit_char, S1, S2),
        % phrase(binary_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((binary_constant_indicator, binary_digit_char, binary_digit_chars), [s(Cs0, [])], [s(Cs, Result0-[])]),
        Result = binary_constant(Result0),
        next_state(Cs, Result, S0, S)
    }.

binary_digit_chars --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "01")
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
binary_digit_chars -->
    binary_digit_char,
    binary_digit_chars.

binary_constant_indicator --> state(S0, S),
    {   S0 = s(['0', 'b'|Cs], _),
        % next_state(Cs, Result, S0, S)
        S = s(Cs, ['0', 'b'|T]-T)
    }.

octal_constant --> state(S0, S),
    {   S0 = s(Cs0, _),
        % phrase(octal_constant_indicator, [s(Cs0, [])], S1),
        % phrase(octal_digit_char, S1, S2),
        % phrase(octal_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((octal_constant_indicator, octal_digit_char, octal_digit_chars),
            [s(Cs0, [])], [s(Cs, Result0-[])]),
        Result = octal_constant(Result0),
        next_state(Cs, Result, S0, S)
    }.

octal_digit_chars --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "01234567")
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
octal_digit_chars -->
    octal_digit_char,
    octal_digit_chars.

octal_constant_indicator --> state(S0, S),
    {   S0 = s(['0', 'o'|Cs], _),
        % next_state(Cs, Result, S0, S)
        S = s(Cs, ['0', 'o'|T]-T)
    }.

hexadecimal_constant --> state(S0, S),
    {   S0 = s(Cs0, _),
        % phrase(hexadecimal_constant_indicator, [s(Cs0, [])], S1),
        % phrase(hexadecimal_digit_char, S1, S2),
        % phrase(hexadecimal_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((hexadecimal_constant_indicator, hexadecimal_digit_char, hexadecimal_digit_chars), [s(Cs0, [])], [s(Cs, Result0-[])]),
        Result = hexadecimal_constant(Result0),
        next_state(Cs, Result, S0, S)
    }.

hexadecimal_digit_chars --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "012345678AaBbCcDdEeFf")
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
hexadecimal_digit_chars -->
    hexadecimal_digit_char,
    hexadecimal_digit_chars.

hexadecimal_constant_indicator --> state(S0, S),
    {   S0 = s(['0', 'x'|Cs], _),
        % next_state(Cs, Result, S0, S)
        S = s(Cs, ['0', 'x'|T]-T)
    }.

float_number_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(integer_constant, [s(Cs0, [])], S1),
        phrase(fraction, S1, S2),
        (   phrase(exponent, S2, S3) -> true
        ;   S3 = S2
        ),
        S3 = s(Cs, Result-[]),
        next_state(Cs, Result, S0, S)
    }.

fraction --> state(S0, S),
    {   S0 = s(Cs0, _),
        % phrase(decimal_point_char, [s(Cs0, [])], S1),
        % phrase(decimal_digit_char, S1, S2),
        % phrase(decimal_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((decimal_point_char, decimal_digit_char, decimal_digit_chars),
            [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

decimal_digit_chars --> state(S0, S),
    {   S0 = s(Cs, Stack0),
        (   Cs = [] -> true
        ;   Cs = [C|_] -> maplist(dif(C), "0123456789")
        ),
        (   Stack0 = [] -> Stack = []-[]
        ;   Stack0 = _-[] -> Stack = Stack0
        ),
        S = s(Cs, Stack)
    }.
decimal_digit_chars -->
    decimal_digit_char,
    decimal_digit_chars.

exponent --> state(S0, S),
    {   S0 = s(Cs0, _),
        % phrase(exponent_char, [s(Cs0, [])], S1),
        % phrase(sign, S1, S2),
        % phrase(integer_constant, S2, [s(Cs, Result-[])]),
        phrase((exponent_char, sign, integer_constant), [s(Cs0, [])],
            [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
    }.

sign --> state(S0, S),
    {   S0 = s(Cs0, _),
        (   member(Shift, [negative_sign_char, positive_sign_char]),
            phrase(Shift, [s(Cs0, [])], [s(Cs, Result-[])]) ->
            next_state(Cs, Result, S0, S)
        ;   S = s(Cs0, []-[])  % No sign.
        )
    }.

positive_sign_char --> state(S0, S),
    {   S0 = s(['+'|Cs], _),
        next_state(Cs, '+', S0, S)
    }.

negative_sign_char --> state(S0, S),
    {   S0 = s(['-'|Cs], _),
        next_state(Cs, '-', S0, S)
    }.

decimal_point_char --> state(S0, S),
    {   S0 = s(['.'|Cs], _),
        next_state(Cs, '.', S0, S)
    }.

exponent_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "Ee"),
        next_state(Cs, C, S0, S)
    }.

double_quoted_list_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase((double_quote_char, double_quoted_items, double_quote_char),
            [s(Cs0, [])], [s(Cs, Result-[])]),
        next_state(Cs, Result, S0, S)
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
    {   S0 = s(Cs0, _),
        member(Shift, [double_quoted_character, continuation_escape_sequence]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, Result, S0, S)
        insert(Cs, R-U, S0, S)
    }.

%back_quoted_string --> state(S0, S),
%    {   S0 = s(Cs0, _),
%        phrase((back_quoted_char, back_quoted_items, back_quoted_char),
%            [s(Cs0, [])], [s(Cs, Result-[])]),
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
%        phrase(Shift, [s(Cs0, [])], [s(Cs, Result-[])]),
%        next_state(Cs, Result, S0, S)
%    }.
%

open_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(open_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

close_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(close_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

open_list_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(open_list_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

close_list_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(close_list_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

open_curly_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(open_curly_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

close_curly_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(close_curly_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

head_tail_separator_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(head_tail_separator_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

comma_token --> state(S0, S),
    {   S0 = s(Cs0, _),
        phrase(comma_char, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

end_token --> state(S0, S),  % This token is trouble.
    {   S0 = s(Cs0, _),
        (   Cs0 = [C] ->
            phrase(end_char, [s([C], [])], [s(Cs, R-U)])
        ;   Cs0 = [_, C1|Cs1],
            % Cs = [C1|Cs1],
            member(Shift, [layout_char, end_line_comment_char]),
            phrase(Shift, [s([C1|Cs1], [])], [_]) ->
            phrase(end_char, [s(Cs0, [])], [s(Cs, R-U)])
        ),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

end_char --> state(S0, S),
    {   S0 = s(['.'|Cs], _),
        % next_state(Cs, '.', S0, S)
        insert(Cs, ['.'|T]-T, S0, S)
    }.

char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [graphic_char, alphanumeric_char, solo_char, layout_char,
            meta_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

graphic_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "#$&*+-./:<=>?@^~"),
        % next_state(Cs, C, S0, S)
        insert(Cs, [C|T]-T, S0, S)
    }.

alphanumeric_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [alpha_char, decimal_digit_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % R_ = [R],
        % next_state(Cs, Result, S0, S)
        insert(Cs, R-U, S0, S)
    }.

alpha_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [underscore_char, letter_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % R_ = [R],
        % next_state(Cs, Result, S0, S)
        insert(Cs, R-U, S0, S)
    }.

letter_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [capital_letter_char, small_letter_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % R_ = [R],
        % next_state(Cs, R_, S0, S)
        insert(Cs, R-U, S0, S)
    }.

small_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "abcdefghijklmnopqrstuvwxyz"),
        % next_state(Cs, C, S0, S)
        insert(Cs, [C|T]-T, S0, S)
    }.

capital_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"),
        % next_state(Cs, C, S0, S)
        insert(Cs, [C|T]-T, S0, S)
    }.

decimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "0123456789"),
        % next_state(Cs, C, S0, S)
        insert(Cs, [C|T]-T, S0, S)
    }.

binary_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "01"),
        % next_state(Cs, C, S0, S)
        insert(Cs, [C|T]-T, S0, S)
    }.

octal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "01234567"),
        % next_state(Cs, C, S0, S)
        insert(Cs, [C|T]-T, S0, S)
    }.

hexadecimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], _),
        member(C, "012345678AaBbCcDdEeFf"),
        % next_state(Cs, C, S0, S)
        insert(Cs, [C|T]-T, S0, S)
    }.

underscore_char --> state(S0, S),
    {   S0 = s(['_'|Cs], _),
        % next_state(Cs, '_', S0, S)
        insert(Cs, ['_'|T]-T, S0, S)
    }.

solo_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [cut_char, open_char, close_char, comma_char,
            semicolon_char, open_list_char, close_list_char, open_curly_char,
            close_curly_char, head_tail_separator_char, end_line_comment_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

cut_char --> state(S0, S),
    {   S0 = s(['!'|Cs], _),
        % next_state(Cs, '!', S0, S)
        insert(Cs, ['!'|T]-T, S0, S)
    }.

open_char --> state(S0, S),
    {   S0 = s(['('|Cs], _),
        % next_state(Cs, '(', S0, S)
        insert(Cs, ['('|T]-T, S0, S)
    }.

close_char --> state(S0, S),
    {   S0 = s([')'|Cs], _),
        % next_state(Cs, ')', S0, S)
        insert(Cs, [')'|T]-T, S0, S)
    }.

comma_char --> state(S0, S),
    {   S0 = s([','|Cs], _),
        % next_state(Cs, ',', S0, S)
        insert(Cs, [','|T]-T, S0, S)
    }.

semicolon_char --> state(S0, S),
    {   S0 = s([';'|Cs], _),
        % next_state(Cs, ';', S0, S)
        insert(Cs, [';'|T]-T, S0, S)
    }.

open_list_char --> state(S0, S),
    {   S0 = s(['['|Cs], _),
        % next_state(Cs, '[', S0, S)
        insert(Cs, ['['|T]-T, S0, S)
    }.

close_list_char --> state(S0, S),
    {   S0 = s([']'|Cs], _),
        % next_state(Cs, ']', S0, S)
        insert(Cs, [']'|T]-T, S0, S)
    }.

open_curly_char --> state(S0, S),
    {   S0 = s(['{'|Cs], _),
        % next_state(Cs, '{', S0, S)
        insert(Cs, ['{'|T]-T, S0, S)
    }.

close_curly_char --> state(S0, S),
    {   S0 = s(['}'|Cs], _),
        % next_state(Cs, '}', S0, S)
        insert(Cs, ['}'|T]-T, S0, S)
    }.

head_tail_separator_char --> state(S0, S),
    {   S0 = s(['|'|Cs], _),
        % next_state(Cs, '|', S0, S)
        insert(Cs, ['|'|T]-T, S0, S)
    }.

end_line_comment_char --> state(S0, S),
    {   S0 = s(['%'|Cs], _),
        % next_state(Cs, '%', S0, S)
        insert(Cs, ['%'|T]-T, S0, S)
    }.

layout_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [space_char, horizontal_tab_char, new_line_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % R_ = [R],
        % next_state(Cs, R_, S0, S)
        insert(Cs, R-U, S0, S)
    }.

space_char --> state(S0, S),
    {   S0 = s([' '|Cs], _),
        % next_state(Cs, ' ', S0, S)
        insert(Cs, [' '|T]-T, S0, S)
    }.

horizontal_tab_char --> state(S0, S),
    {   S0 = s(['\t'|Cs], _),
        % next_state(Cs, '\t', S0, S)
        insert(Cs, ['\t'|T]-T, S0, S)
    }.

new_line_char --> state(S0, S),
    {   S0 = s(['\n'|Cs], _),
        % next_state(Cs, '\n', S0, S)
        insert(Cs, ['\n'|T]-T, S0, S)
    }.

meta_char --> state(S0, S),
    {   S0 = s(Cs0, _),
        member(Shift, [backslash_char, single_quote_char, double_quote_char,
            back_quote_char]),
        phrase(Shift, [s(Cs0, [])], [s(Cs, R-U)]),
        % next_state(Cs, R, S0, S)
        insert(Cs, R-U, S0, S)
    }.

backslash_char --> state(S0, S),
    {   S0 = s(['\\'|Cs], _),
        % next_state(Cs, '\\', S0, S)
        insert(Cs, ['\\'|T]-T, S0, S)
    }.

single_quote_char --> state(S0, S),
    {   S0 = s(['\''|Cs], _),
        % next_state(Cs, '\'', S0, S)
        insert(Cs, ['\''|T]-T, S0, S)
    }.

double_quote_char --> state(S0, S),
    {   S0 = s(['"'|Cs], _),
        % next_state(Cs, '"', S0, S)
        insert(Cs, ['"'|T]-T, S0, S)
    }.

back_quote_char --> state(S0, S),
    {   S0 = s(['`'|Cs], _),
        % next_state(Cs, '`', S0, S)
        insert(Cs, ['`'|T]-T, S0, S)
    }.


append_([]) --> [].
append_([A|As]) --> [[A]], append_(As).

/*
:- use_module(library(pio)).
:- use_module(library(format)).

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

check0 :-
    %phrase_from_file(seq(Ss), 'parser.pl'),
    phrase_from_file(seq(Ss), '/tmp/clpz.pl'),
    append(_, Cs0, Ss),
    write('checking...'), nl, nl,
    phrase(read_term, [s(Cs0, [])], [s(_, Result-[])]),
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
    phrase(read_term, [s(Cs0, [])], [s(Cs, Result-[])]),
    % append(Cs1, Cs, Cs0),
    % portray_clause(Cs1), nl,
    portray_clause(Result), nl,
    check(Cs).
% */
