:- use_module(library(dcgs)).
:- use_module(library(charsio), [char_type/2]).

% Source: https://doc.rust-lang.org/reference/tokens.html

% Keywords.

kw("as") --> [as].
kw("break") --> [break].
kw("const") --> [const].
kw("crate") --> [crate].
kw("else") --> [else].
kw("enum") --> [enum].
kw("extern") --> [extern].
kw("false") --> [false].
kw("false") --> [false].
kw("fn") --> [fn].
kw("for") --> [for].
kw("if") --> [if].
kw("impl") --> [impl].
kw("in") --> [in].
kw("let") --> [let].
kw("loop") --> [loop].
kw("match") --> [match].
kw("mod") --> [mod].
kw("move") --> [move].
kw("mut") --> [mut].
kw("pub") --> [pub].
kw("ref") --> [ref].
kw("return") --> [return].
kw("self") --> [self].
kw("Self") --> ['Self'].
kw("static") --> [static].
kw("struct") --> [struct].
kw("super") --> [super].
kw("trait") --> [trait].
kw("true") --> [true].
kw("type") --> [type].
kw("unsafe") --> [unsafe].
kw("use") --> [use].
kw("where") --> [where].
kw("while") --> [while].

kw("union") --> [union].
kw("dyn") --> [dyn].
kw("async") --> [async].
kw("await") --> [await].

keywords([]) --> [].
keywords([T|Ts]) --> keyword(T), keywords(Ts).

keyword(id(Cs)) --> kw(Cs), !.
keyword(T) --> [T].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tokens.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

ws --> [C], { char_type(C, whitespace) }, !, ws.
ws --> [].

% Greedy.
tokens([T|Ts]) --> ws, token(T), !, tokens(Ts).
tokens([]) --> [].

token(T) --> identifier_token(T), !.
token(T) --> literal_token(T), !.
token(T) --> comment_token(T), !.
token(T) --> slash_token(T), !.
token(T) --> lifetime_token(T), !.
token(T) --> semi_token(T), !.
token(T) --> comma_token(T), !.
token(T) --> dot_token(T), !.
token(T) --> open_paren_token(T), !.
token(T) --> close_paren_token(T), !.
token(T) --> open_brace_token(T), !.
token(T) --> close_brace_token(T), !.
token(T) --> at_token(T), !.
token(T) --> pound_token(T), !.
token(T) --> tilde_token(T), !.
token(T) --> question_token(T), !.
token(T) --> colon_token(T), !.
token(T) --> dollar_token(T), !.
token(T) --> equal_token(T), !.
token(T) --> bang_token(T), !.
token(T) --> less_token(T), !.
token(T) --> greater_token(T), !.
token(T) --> minus_token(T), !.
token(T) --> and_token(T), !.
token(T) --> or_token(T), !.
token(T) --> plus_token(T), !.
token(T) --> star_token(T), !.
token(T) --> slash_token(T), !.
token(T) --> caret_token(T), !.
token(T) --> percent_token(T), !.

identifier_token(id([C|Cs])) --> alphabetic_char(C), alphanumeric_chars(Cs).
identifier_token(id([C|Cs])) --> underscore_char(C), alphanumeric_chars(Cs).

lifetime_token(lifetime([C|Cs])) -->
    single_quote_char(_), alphanumeric_chars([C|Cs]).

% TODO: Finish this.
literal_token(T) --> integer_token(T).
literal_token(T) --> str_token(T).

semi_token(semi) --> semicolon_char(_).
comma_token(comma) --> comma_char(_).
dot_token(dot) --> dot_char(_).
open_paren_token(open_paren) --> open_paren_char(_).
close_paren_token(close_paren) --> close_paren_char(_).
open_brace_token(open_brace) --> open_brace_char(_).
close_brace_token(close_brace) --> close_brace_char(_).
at_token(at) --> at_char(_).
pound_token(pound) --> pound_char(_).
tilde_token(tilde) --> tilde_char(_).
question_token(question) --> question_char(_).
colon_token(colon) --> colon_char(_).
dollar_token(dollar) --> dollar_char(_).
equal_token(equal) --> equal_char(_).
bang_token(bang) --> bang_char(_).
less_token(less) --> less_char(_).
greater_token(greater) --> greater_char(_).
minus_token(minus) --> minus_char(_).
and_token(and) --> and_char(_).
or_token(or) --> or_char(_).
plus_token(plus) --> plus_char(_).
star_token(star) --> star_char(_).
slash_token(slash) --> slash_char(_).
caret_token(caret) --> caret_char(_).
percent_token(percent) --> percent_char(_).

comment_token(T) --> line_comment_token(T).
comment_token(T) --> block_comment_token(T).

% Greedy.
integer_token(literal(integer, [C|Cs])) -->
    [C], decimal_digit_char(C), { C \= '0' },
    decimal_digit_chars(Cs).
integer_token(literal(integer, [C])) --> zero_char(C).

str_token(literal(str, Cs)) -->
    double_quote_char(_),
    str_chars(Cs),
    double_quote_char(_).

% Greedy.
% TODO: Finish this.
str_chars([\|Cs]) --> "\\\\", !, str_chars(Cs).
str_chars(['"'|Cs]) --> "\\""", !, str_chars(Cs).
str_chars(['\0\'|Cs]) --> "\\0", !, str_chars(Cs). % '
str_chars(['\n'|Cs]) --> "\\n", !, str_chars(Cs).
str_chars(['\r'|Cs]) --> "\\r", !, str_chars(Cs).
str_chars(['\t'|Cs]) --> "\\t", !, str_chars(Cs).
str_chars([C|Cs]) -->
    "\x", !, { Cs0 = [_, _] }, seq(Cs0),
    {   append(Cs0, "\\", Cs1),
        catch(number_chars(N, Cs1), _, false),
        char_code(C, N)
    },
    str_chars(Cs).
str_chars([C|Cs]) --> [C], str_chars(Cs).
str_chars([]) --> [].

line_comment_token(line_comment(Cs)) -->
    slash_char(_), slash_char(_), seq(Cs), "\n".

block_comment_token(block_comment(Cs)) -->
    slash_char(_), star_char(_), seq(Cs), star_char(_), slash_char(_).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Greedy.
alphanumeric_chars([C|Cs]) --> alphanumeric_char(C), alphanumeric_chars(Cs).
alphanumeric_chars([]) --> [].

alphanumeric_char(C) --> [C], { char_type(C, alphanumeric) }.
alphabetic_char(C) --> [C], { char_type(C, alphabetic) }.
numeric_char(C) --> [C], { char_type(C, numeric) }.

% Greedy.
decimal_digit_chars([C|Cs]) --> decimal_digit_char(C), decimal_digit_chars(Cs).
decimal_digit_chars([]) --> [].

zero_char('0') --> "0".
decimal_digit_char(C) --> [C], { member(C, "0123456789") }.

tilde_char(~) --> "~".

bang_char(!) --> "!".
at_char(@) --> "@".
pound_char(#) --> "#".
dollar_char($) --> "$".
percent_char('%') --> "%".
caret_char(^) --> "^".
and_char(&) --> "&".
star_char(*) --> "*".
open_paren_char('(') --> "(".
close_paren_char(')') --> ")".
minus_char(-) --> "-".
underscore_char('_') --> "_".
equal_char(=) --> "=".
plus_char(+) --> "+".

open_list_char('[') --> "[".
close_list_char(']') --> "]".
open_brace_char('{') --> "{".
close_brace_char('}') --> "}".

semicolon_char(;) --> ";".
colon_char(:) --> ":".
single_quote_char('''') --> "'".
double_quote_char('"') --> """".
backslash_char(\) --> "\\".
or_char('|') --> "|".

comma_char(',') --> ",".
less_char(<) --> "<".
dot_char('.') --> ".".
greater_char(>) --> ">".
slash_char(/) --> "/".
question_char(?) --> "?".
