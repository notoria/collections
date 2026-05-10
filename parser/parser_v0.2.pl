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

term(anonvar).
term(clause).
term(cons).
term(constant).
term(var).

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
    {   S0 = s(Cs0, Ls0-T0),
        phrase(tokens, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [term(Result)|T]
        ;   Ls = Ls0,
            T0 = [term(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

tokens --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true
        ;   \+ phrase(token, [s(Cs, []-[])], _)  % Bad.
        )
    }.
tokens -->
    token,
    tokens.

read_term --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((term, end), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [read_term(Result)|T]
        ;   Ls = Ls0,
            T0 = [read_term(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [name, variable, integer, float_number,
            double_quoted_list, open, open_ct, close, open_list, close_list,
            open_curly, close_curly, ht_sep, comma]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [token(Result)|T]
        ;   Ls = Ls0,
            T0 = [token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

name --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(name_token, S1, [s(Cs, Result-[])])
        ;   phrase(name_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [name(Result)|T]
        ;   Ls = Ls0,
            T0 = [name(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

variable --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(variable_token, S1, [s(Cs, Result-[])])
        ;   phrase(variable_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [variable(Result)|T]
        ;   Ls = Ls0,
            T0 = [variable(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

integer --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(integer_token, S1, [s(Cs, Result-[])])
        ;   phrase(integer_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [integer(Result)|T]
        ;   Ls = Ls0,
            T0 = [integer(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

float_number --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(float_number_token, S1, [s(Cs, Result-[])])
        ;   phrase(float_number_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [float_number(Result)|T]
        ;   Ls = Ls0,
            T0 = [float_number(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

double_quoted_list --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(double_quoted_list_token, S1, [s(Cs, Result-[])])
        ;   phrase(double_quoted_list_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [double_quoted_list(Result)|T]
        ;   Ls = Ls0,
            T0 = [double_quoted_list(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

open --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((layout_text_sequence, open_token), [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [open(Result)|T]
        ;   Ls = Ls0,
            T0 = [open(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_ct --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(open_token, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [open_ct(Result)|T]
        ;   Ls = Ls0,
            T0 = [open_ct(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

close --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(close_token, S1, [s(Cs, Result-[])])
        ;   phrase(close_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [close(Result)|T]
        ;   Ls = Ls0,
            T0 = [close(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_list --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(open_list_token, S1, [s(Cs, Result-[])])
        ;   phrase(open_list_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [open_list(Result)|T]
        ;   Ls = Ls0,
            T0 = [open_list(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_list --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(close_list_token, S1, [s(Cs, Result-[])])
        ;   phrase(close_list_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [close_list(Result)|T]
        ;   Ls = Ls0,
            T0 = [close_list(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_curly --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(open_curly_token, S1, [s(Cs, Result-[])])
        ;   phrase(open_curly_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [open_curly(Result)|T]
        ;   Ls = Ls0,
            T0 = [open_curly(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_curly --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(close_curly_token, S1, [s(Cs, Result-[])])
        ;   phrase(close_curly_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [close_curly(Result)|T]
        ;   Ls = Ls0,
            T0 = [close_curly(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

ht_sep --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(head_tail_separator_token, S1, [s(Cs, Result-[])])
        ;   phrase(head_tail_separator_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [ht_sep(Result)|T]
        ;   Ls = Ls0,
            T0 = [ht_sep(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

comma --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(comma_token, S1, [s(Cs, Result-[])])
        ;   phrase(comma_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [comma(Result)|T]
        ;   Ls = Ls0,
            T0 = [comma(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

end --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(layout_text_sequence, [s(Cs0, []-[])], S1) ->
            phrase(end_token, S1, [s(Cs, Result-[])])
        ;   phrase(end_token, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [end(Result)|T]
        ;   Ls = Ls0,
            T0 = [end(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

layout_text_sequence --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((layout_text, layout_texts), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [layout_text_sequence(Result)|T]
        ;   Ls = Ls0,
            T0 = [layout_text_sequence(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [layout_char, comment]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [layout_text(Result)|T]
        ;   Ls = Ls0,
            T0 = [layout_text(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

comment --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [single_line_comment, bracketed_comment]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [comment(Result)|T]
        ;   Ls = Ls0,
            T0 = [comment(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

single_line_comment --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        % phrase((end_line_comment_char, chars), [s(Cs0, []-[])], S1),
        phrase((end_line_comment_char, comment_text_),
            [s(Cs0, []-[])], S1),
        (   phrase(new_line_char, S1, [s(Cs, Result-[])]) -> true
        ;   S1 = [s(Cs, Result-[])]  % New
        ),
        (   Ls0 = [] ->
            Ls = [single_line_comment(Result)|T]
        ;   Ls = Ls0,
            T0 = [single_line_comment(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

comment_text_ --> state(S),
    {   S = s(Cs, _),
        (   Cs = [] -> true  % New
        ;   Cs = ['\n'|_]
        )
    }.
comment_text_ --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-_),
        dif(C, '\n'),
        (   Ls0 = [comment_text(Ts-U0)] ->
            U0 = [C0|U],
            Ls = [comment_text(Ts-U)|T]
        ;   Ls = [comment_text([C0|U]-U)|T]
        ),
        S = s(Cs, Ls-T)
    },
    comment_text_.

bracketed_comment --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        % phrase((comment_open, chars, comment_close), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        phrase((comment_open, comment_text12, comment_close), [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [bracketed_comment(Result)|T]
        ;   Ls = Ls0,
            T0 = [bracketed_comment(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

comment_text12 --> state(S),
    { S = s(['*', '/'|_], _) }.
comment_text12 --> state(S0, S),
    {   S0 = s(Cs0, Ls0-_),
        (   Cs0 = [] -> false
        ;   Cs0 = [_] -> false
        ;   Cs0 = [C0, C1|Cs1] ->
            dif([C0, C1], "*/"),
            Cs = [C1|Cs1],
            (   Ls0 = [comment_text(Ts-U0)] ->
                U0 = [C0|U],
                Ls = [comment_text(Ts-U)|T]
            ;   Ls = [comment_text([C0|U]-U)|T]
            )
        ),
        S = s(Cs, Ls-T)
    },
    comment_text12.

comment_open --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((comment_1_char, comment_2_char), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [comment_open(Result)|T]
        ;   Ls = Ls0,
            T0 = [comment_open(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

comment_close --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((comment_2_char, comment_1_char), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [comment_open(Result)|T]
        ;   Ls = Ls0,
            T0 = [comment_open(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

comment_1_char --> state(S0, S),
    {   S0 = s(['/'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [comment_1_char('/')|T]
        ;   Ls = Ls0,
            T0 = [comment_1_char('/')|T]
        ),
        S = s(Cs, Ls-T)
    }.

comment_2_char --> state(S0, S),
    {   S0 = s(['*'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [comment_2_char('*')|T]
        ;   Ls = Ls0,
            T0 = [comment_2_char('*')|T]
        ),
        S = s(Cs, Ls-T)
    }.

name_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [letter_digit_token, graphic_token, quoted_token,
            semicolon_token, cut_token]),
        phrase(Shift, [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [name_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [name_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

letter_digit_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((small_letter_char, alphanumeric_chars), [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [letter_digit_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [letter_digit_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

graphic_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((graphic_token_char, graphic_token_chars), [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [graphic_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [graphic_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

graphic_token_chars --> state(S),
    {   S = s(Cs, Ls-_),
        (   Cs = [] ->
            (   Ls = [] -> true
            ;   Ls = [H] ->
                % New.
                dif(H, graphic_token_char([graphic_char('.')]))
            ;   true
            )
        ;   Cs = [C|_] ->
            % Greedy.
            maplist(dif(C), "\\#$&*+-./:<=>?@^~"),
            (   Ls = [] -> true
            ;   Ls = [graphic_token_char([graphic_char('.')])] ->
                maplist(dif(C), " \t\n%")
            ;   true
            )
        )
    }.
graphic_token_chars -->
    graphic_token_char,
    graphic_token_chars.

graphic_token_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [graphic_char, backslash_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [graphic_token_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [graphic_token_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

quoted_token --> state(S0, S),
    % Error with: Cs = "'\''", but correct with: Cs = ['\'', '\\', '\'', '\']
    {   S0 = s(Cs0, Ls0-T0),
        % phrase((single_quote_char, single_quoted_items, single_quote_char),
        %    [s(Cs0, []-[])], [s(Cs, Result-[])]),
        phrase(single_quote_char, [s(Cs0, []-[])], S1),
        (   phrase(single_quoted_items, S1, S2) -> true
        ;   S2 = S1
        ),
        phrase(single_quote_char, S2, [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [quoted_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [quoted_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [single_quoted_character, continuation_escape_sequence]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [single_quoted_item(Result)|T]
        ;   Ls = Ls0,
            T0 = [single_quoted_item(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

continuation_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((backslash_char, new_line_char), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [continuation_escape_sequence(Result)|T]
        ;   Ls = Ls0,
            T0 = [continuation_escape_sequence(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

semicolon_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(semicolon_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [semicolon_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [semicolon_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

cut_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(cut_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [cut_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [cut_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

single_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [non_quote_char, (single_quote_char, single_quote_char),
            double_quote_char, back_quote_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [single_quoted_character(Result)|T]
        ;   Ls = Ls0,
            T0 = [single_quoted_character(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

double_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [non_quote_char, single_quote_char,
            (double_quote_char, double_quote_char), back_quote_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [double_quoted_character(Result)|T]
        ;   Ls = Ls0,
            T0 = [double_quoted_character(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

back_quoted_character --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [non_quote_char, single_quote_char, double_quote_char,
            (back_quote_char, back_quote_char)]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [back_quoted_character(Result)|T]
        ;   Ls = Ls0,
            T0 = [back_quoted_character(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

non_quote_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [graphic_char, alphanumeric_char, solo_char, space_char,
            meta_escape_sequence, control_escape_sequence,
            octal_escape_sequence, hexadecimal_escape_sequence]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [non_quote_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [non_quote_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

meta_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((backslash_char, meta_char), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [meta_escape_sequence(Result)|T]
        ;   Ls = Ls0,
            T0 = [meta_escape_sequence(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

control_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((backslash_char, symbolic_control_char), [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [control_escape_sequence(Result)|T]
        ;   Ls = Ls0,
            T0 = [control_escape_sequence(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_control_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [symbolic_alert_char, symbolic_backspace_char,
            symbolic_carriage_return_char, symbolic_form_feed_char,
            symbolic_horizontal_tab_char, symbolic_new_line_char,
            symbolic_vertical_tab_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [symbolic_control_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [symbolic_control_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_alert_char --> state(S0, S),
    {   S0 = s(['\a'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_alert_char('\a')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_alert_char('\a')|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_backspace_char --> state(S0, S),
    {   S0 = s(['\b'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_backspace_char('\b')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_backspace_char('\b')|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_carriage_return_char --> state(S0, S),
    {   S0 = s(['\r'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_carriage_return_char('\r')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_carriage_return_char('\r')|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_form_feed_char --> state(S0, S),
    {   S0 = s(['\f'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_form_feed_char('\f')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_form_feed_char('\f')|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_horizontal_tab_char --> state(S0, S),
    {   S0 = s(['\t'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_horizontal_tab_char('\t')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_horizontal_tab_char('\t')|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_new_line_char --> state(S0, S),
    {   S0 = s(['\n'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_new_line_char('\n')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_new_line_char('\n')|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_vertical_tab_char --> state(S0, S),
    {   S0 = s(['\v'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_vertical_tab_char('\v')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_vertical_tab_char('\v')|T]
        ),
        S = s(Cs, Ls-T)
    }.

octal_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((backslash_char, octal_digit_char, octal_digit_chars, backslash_char), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [octal_escape_sequence(Result)|T]
        ;   Ls = Ls0,
            T0 = [octal_escape_sequence(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

hexadecimal_escape_sequence --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((backslash_char, symbolic_hexadecimal_char, hexadecimal_digit_char, hexadecimal_digit_chars, backslash_char), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [hexadecimal_escape_sequence(Result)|T]
        ;   Ls = Ls0,
            T0 = [hexadecimal_escape_sequence(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

symbolic_hexadecimal_char --> state(S0, S),
    {   S0 = s(['x'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [symbolic_hexadecimal_char('x')|T]
        ;   Ls = Ls0,
            T0 = [symbolic_hexadecimal_char('x')|T]
        ),
        S = s(Cs, Ls-T)
    }.

variable_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [anonymous_variable, named_variable]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [variable_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [variable_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

anonymous_variable --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(variable_indicator_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Cs = [C|_] ->
            maplist(dif(C),
                "_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        ;   true
        ),
        (   Ls0 = [] ->
            Ls = [anonymous_variable(Result)|T]
        ;   Ls = Ls0,
            T0 = [anonymous_variable(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

named_variable --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   phrase(variable_indicator_char, [s(Cs0, []-[])], S1),
            phrase(alphanumeric_char, S1, S2),
            phrase(alphanumeric_chars, S2, S3) %-> true
        ;   phrase(capital_letter_char, [s(Cs0, []-[])], S1),
            phrase(alphanumeric_chars, S1, S2) , S3 = S2
        ),
        S3 = [s(Cs, Result-[])],
        (   Ls0 = [] ->
            Ls = [named_variable(Result)|T]
        ;   Ls = Ls0,
            T0 = [named_variable(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(Cs0, Ls0-T0),
        phrase(underscore_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [variable_indicator_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [variable_indicator_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

integer_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [integer_constant, character_code_constant,
            binary_constant, octal_constant, hexadecimal_constant]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [integer_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [integer_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

integer_constant --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((decimal_digit_char, decimal_digit_chars),
            [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [integer_constant(Result)|T]
        ;   Ls = Ls0,
            T0 = [integer_constant(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

character_code_constant --> state(S0, S),
    {   S0 = s(['0'|Cs0], Ls0-T0),
        phrase((single_quote_char, single_quoted_character), [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [character_code_constant(['0'|Result])|T]
        ;   Ls = Ls0,
            T0 = [character_code_constant(['0'|Result])|T]
        ),
        S = s(Cs, Ls-T)
    }.

binary_constant --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        % phrase(binary_constant_indicator, [s(Cs0, []-[])], S1),
        % phrase(binary_digit_char, S1, S2),
        % phrase(binary_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((binary_constant_indicator, binary_digit_char, binary_digit_chars), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [binary_constant(Result)|T]
        ;   Ls = Ls0,
            T0 = [binary_constant(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(['0', 'b'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [binary_constant_indicator("0x")|T]
        ;   Ls = Ls0,
            T0 = [binary_constant_indicator("0x")|T]
        ),
        S = s(Cs, Ls-T)
    }.

octal_constant --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        % phrase(octal_constant_indicator, [s(Cs0, []-[])], S1),
        % phrase(octal_digit_char, S1, S2),
        % phrase(octal_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((octal_constant_indicator, octal_digit_char, octal_digit_chars),
            [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [octal_constant(Result)|T]
        ;   Ls = Ls0,
            T0 = [octal_constant(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(['0', 'o'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [octal_constant_indicator("0x")|T]
        ;   Ls = Ls0,
            T0 = [octal_constant_indicator("0x")|T]
        ),
        S = s(Cs, Ls-T)
    }.

hexadecimal_constant --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        % phrase(hexadecimal_constant_indicator, [s(Cs0, []-[])], S1),
        % phrase(hexadecimal_digit_char, S1, S2),
        % phrase(hexadecimal_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((hexadecimal_constant_indicator, hexadecimal_digit_char, hexadecimal_digit_chars), [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [hexadecimal_constant(Result)|T]
        ;   Ls = Ls0,
            T0 = [hexadecimal_constant(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(['0', 'x'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [hexadecimal_constant_indicator("0x")|T]
        ;   Ls = Ls0,
            T0 = [hexadecimal_constant_indicator("0x")|T]
        ),
        S = s(Cs, Ls-T)
    }.

float_number_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(integer_constant, [s(Cs0, []-[])], S1),
        phrase(fraction, S1, S2),
        (   phrase(exponent, S2, S3) -> true
        ;   S3 = S2
        ),
        S3 = s(Cs, Result-[]),
        (   Ls0 = [] ->
            Ls = [float_number_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [float_number_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

fraction --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        % phrase(decimal_point_char, [s(Cs0, []-[])], S1),
        % phrase(decimal_digit_char, S1, S2),
        % phrase(decimal_digit_chars, S2, [s(Cs, Result-[])]),
        phrase((decimal_point_char, decimal_digit_char, decimal_digit_chars),
            [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [fraction(Result)|T]
        ;   Ls = Ls0,
            T0 = [fraction(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(Cs0, Ls0-T0),
        % phrase(exponent_char, [s(Cs0, []-[])], S1),
        % phrase(sign, S1, S2),
        % phrase(integer_constant, S2, [s(Cs, Result-[])]),
        phrase((exponent_char, sign, integer_constant), [s(Cs0, []-[])],
            [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [exponent(Result)|T]
        ;   Ls = Ls0,
            T0 = [exponent(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

sign --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        (   member(Shift, [negative_sign_char, positive_sign_char]),
            phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]) ->
            (   Ls0 = [] ->
                Ls = [sign(Result)|T]
            ;   Ls = Ls0,
            T0 = [sign(Result)|T]
            ),
            S = s(Cs, Ls-T)
        ;   S = S0  % No sign.
        )
    }.

positive_sign_char --> state(S0, S),
    {   S0 = s(['+'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [positive_sign_char('+')|T]
        ;   Ls = Ls0,
            T0 = [positive_sign_char('+')|T]
        ),
        S = s(Cs, Ls-T)
    }.

negative_sign_char --> state(S0, S),
    {   S0 = s(['-'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [negative_sign_char('-')|T]
        ;   Ls = Ls0,
            T0 = [negative_sign_char('-')|T]
        ),
        S = s(Cs, Ls-T)
    }.

decimal_point_char --> state(S0, S),
    {   S0 = s(['.'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [decimal_point_char('.')|T]
        ;   Ls = Ls0,
            T0 = [decimal_point_char('.')|T]
        ),
        S = s(Cs, Ls-T)
    }.

exponent_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "Ee"),
        (   Ls0 = [] ->
            Ls = [exponent_char(C)|T]
        ;   Ls = Ls0,
            T0 = [exponent_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

double_quoted_list_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((double_quote_char, double_quoted_items, double_quote_char),
            [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [double_quoted_list_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [double_quoted_list_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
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
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [double_quoted_character, continuation_escape_sequence]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [double_quoted_item(Result)|T]
        ;   Ls = Ls0,
            T0 = [double_quoted_item(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.
/*
back_quoted_string --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase((back_quoted_char, back_quoted_items, back_quoted_char),
            [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [back_quoted_string(Result)|T]
        ;   Ls = Ls0,
            T0 = [back_quoted_string(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

back_quoted_items --> state(S),
    {   S = s(Cs, Ls0-T0),
        (   Cs = [] -> true
        ;   Cs = ['`'|_] -> true
        )
    }.
back_quoted_items -->
    back_quoted_item,
    back_quoted_items.

back_quoted_item --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [back_quoted_character, continuation_escape_sequence)]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [back_quoted_item(Result)|T]
        ;   Ls = Ls0,
            T0 = [back_quoted_item(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.
% */

open_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(open_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [open_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [open_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(close_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [close_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [close_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_list_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(open_list_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [open_list_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [open_list_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_list_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(close_list_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [close_list_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [close_list_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_curly_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(open_curly_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [open_curly_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [open_curly_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_curly_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(close_curly_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [close_curly_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [close_curly_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

head_tail_separator_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(head_tail_separator_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [head_tail_separator_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [head_tail_separator_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

comma_token --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        phrase(comma_char, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [comma_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [comma_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

end_token --> state(S0, S),  % This token is trouble.
    {   S0 = s(Cs0, Ls0-T0),
        (   Cs0 = [C] ->
            phrase(end_char, [s([C], []-[])], [s(Cs, Result-[])])
        ;   Cs0 = [_, C1|Cs1],
            % Cs = [C1|Cs1],
            member(Shift, [layout_char, end_line_comment_char]),
            phrase(Shift, [s([C1|Cs1], []-[])], [_]) ->
            phrase(end_char, [s(Cs0, []-[])], [s(Cs, Result-[])])
        ),
        (   Ls0 = [] ->
            Ls = [end_token(Result)|T]
        ;   Ls = Ls0,
            T0 = [end_token(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

end_char --> state(S0, S),
    {   S0 = s(['.'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [end_char(".")|T]
        ;   Ls = Ls0,
            T0 = [end_char(".")|T]
        ),
        S = s(Cs, Ls-T)
    }.

char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [graphic_char, alphanumeric_char, solo_char, layout_char,
            meta_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [char(Result)|T]
        ;   Ls = Ls0,
            T0 = [char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

graphic_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "#$&*+-./:<=>?@^~"),
        (   Ls0 = [] ->
            Ls = [graphic_char(C)|T]
        ;   Ls = Ls0,
            T0 = [graphic_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

alphanumeric_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [alpha_char, decimal_digit_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [alphanumeric_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [alphanumeric_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

alpha_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [underscore_char, letter_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [alpha_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [alpha_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

letter_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [capital_letter_char, small_letter_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [letter_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [letter_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

small_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "abcdefghijklmnopqrstuvwxyz"),
        (   Ls0 = [] ->
            Ls = [small_letter_char(C)|T]
        ;   Ls = Ls0,
            T0 = [small_letter_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

capital_letter_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"),
        (   Ls0 = [] ->
            Ls = [capital_letter_char(C)|T]
        ;   Ls = Ls0,
            T0 = [capital_letter_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

decimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "0123456789"),
        (   Ls0 = [] ->
            Ls = [decimal_digit_char(C)|T]
        ;   Ls = Ls0,
            T0 = [decimal_digit_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

binary_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "01"),
        (   Ls0 = [] ->
            Ls = [binary_digit_char(C)|T]
        ;   Ls = Ls0,
            T0 = [binary_digit_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

octal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "01234567"),
        (   Ls0 = [] ->
            Ls = [octal_digit_char(C)|T]
        ;   Ls = Ls0,
            T0 = [octal_digit_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

hexadecimal_digit_char --> state(S0, S),
    {   S0 = s([C|Cs], Ls0-T0),
        member(C, "012345678AaBbCcDdEeFf"),
        (   Ls0 = [] ->
            Ls = [hexadecimal_digit_char(C)|T]
        ;   Ls = Ls0,
            T0 = [hexadecimal_digit_char(C)|T]
        ),
        S = s(Cs, Ls-T)
    }.

underscore_char --> state(S0, S),
    {   S0 = s(['_'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [underscore_char('_')|T]
        ;   Ls = Ls0,
            T0 = [underscore_char('_')|T]
        ),
        S = s(Cs, Ls-T)
    }.

solo_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [cut_char, open_char, close_char, comma_char,
            semicolon_char, open_list_char, close_list_char, open_curly_char,
            close_curly_char, head_tail_separator_char, end_line_comment_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [solo_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [solo_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

cut_char --> state(S0, S),
    {   S0 = s(['!'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [cut_char('!')|T]
        ;   Ls = Ls0,
            T0 = [cut_char('!')|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_char --> state(S0, S),
    {   S0 = s(['('|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [open_char('(')|T]
        ;   Ls = Ls0,
            T0 = [open_char('(')|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_char --> state(S0, S),
    {   S0 = s([')'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [close_char(')')|T]
        ;   Ls = Ls0,
            T0 = [close_char(')')|T]
        ),
        S = s(Cs, Ls-T)
    }.

comma_char --> state(S0, S),
    {   S0 = s([','|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [comma_char(',')|T]
        ;   Ls = Ls0,
            T0 = [comma_char(',')|T]
        ),
        S = s(Cs, Ls-T)
    }.

semicolon_char --> state(S0, S),
    {   S0 = s([';'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [semicolon_char(';')|T]
        ;   Ls = Ls0,
            T0 = [semicolon_char(';')|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_list_char --> state(S0, S),
    {   S0 = s(['['|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [open_list_char('[')|T]
        ;   Ls = Ls0,
            T0 = [open_list_char('[')|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_list_char --> state(S0, S),
    {   S0 = s([']'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [close_list_char(']')|T]
        ;   Ls = Ls0,
            T0 = [close_list_char(']')|T]
        ),
        S = s(Cs, Ls-T)
    }.

open_curly_char --> state(S0, S),
    {   S0 = s(['{'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [open_curly_char('{')|T]
        ;   Ls = Ls0,
            T0 = [open_curly_char('{')|T]
        ),
        S = s(Cs, Ls-T)
    }.

close_curly_char --> state(S0, S),
    {   S0 = s(['}'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [close_curly_char('}')|T]
        ;   Ls = Ls0,
            T0 = [close_curly_char('}')|T]
        ),
        S = s(Cs, Ls-T)
    }.

head_tail_separator_char --> state(S0, S),
    {   S0 = s(['|'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [head_tail_separator_char('|')|T]
        ;   Ls = Ls0,
            T0 = [head_tail_separator_char('|')|T]
        ),
        S = s(Cs, Ls-T)
    }.

end_line_comment_char --> state(S0, S),
    {   S0 = s(['%'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [end_line_comment_char('%')|T]
        ;   Ls = Ls0,
            T0 = [end_line_comment_char('%')|T]
        ),
        S = s(Cs, Ls-T)
    }.

layout_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [space_char, horizontal_tab_char, new_line_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [layout_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [layout_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

space_char --> state(S0, S),
    {   S0 = s([' '|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [space_char(' ')|T]
        ;   Ls = Ls0,
            T0 = [space_char(' ')|T]
        ),
        S = s(Cs, Ls-T)
    }.

horizontal_tab_char --> state(S0, S),
    {   S0 = s(['\t'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [horizontal_tab_char('\t')|T]
        ;   Ls = Ls0,
            T0 = [horizontal_tab_char('\t')|T]
        ),
        S = s(Cs, Ls-T)
    }.

new_line_char --> state(S0, S),
    {   S0 = s(['\n'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [new_line_char('\n')|T]
        ;   Ls = Ls0,
            T0 = [new_line_char('\n')|T]
        ),
        S = s(Cs, Ls-T)
    }.

meta_char --> state(S0, S),
    {   S0 = s(Cs0, Ls0-T0),
        member(Shift, [backslash_char, single_quote_char, double_quote_char,
            back_quote_char]),
        phrase(Shift, [s(Cs0, []-[])], [s(Cs, Result-[])]),
        (   Ls0 = [] ->
            Ls = [meta_char(Result)|T]
        ;   Ls = Ls0,
            T0 = [meta_char(Result)|T]
        ),
        S = s(Cs, Ls-T)
    }.

backslash_char --> state(S0, S),
    {   S0 = s(['\\'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [backslash_char('\\')|T]
        ;   Ls = Ls0,
            T0 = [backslash_char('\\')|T]
        ),
        S = s(Cs, Ls-T)
    }.

single_quote_char --> state(S0, S),
    {   S0 = s(['\''|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [single_quote_char('\'')|T]
        ;   Ls = Ls0,
            T0 = [single_quote_char('\'')|T]
        ),
        S = s(Cs, Ls-T)
    }.

double_quote_char --> state(S0, S),
    {   S0 = s(['"'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [double_quote_char('"')|T]
        ;   Ls = Ls0,
            T0 = [double_quote_char('"')|T]
        ),
        S = s(Cs, Ls-T)
    }.

back_quote_char --> state(S0, S),
    {   S0 = s(['`'|Cs], Ls0-T0),
        (   Ls0 = [] ->
            Ls = [back_quote_char('`')|T]
        ;   Ls = Ls0,
            T0 = [back_quote_char('`')|T]
        ),
        S = s(Cs, Ls-T)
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
    phrase(read_term, [s(Cs0, []-[])], [s(_, Result-[])]),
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
    phrase(read_term, [s(Cs0, []-[])], [s(Cs, Result-[])]),
    % append(Cs1, Cs, Cs0),
    % portray_clause(Cs1), nl,
    portray_clause(Result), nl,
    check(Cs).
