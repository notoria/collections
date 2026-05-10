:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists), [append/3, member/2]).

% Token type
% Single-character
% left_paren, right_paren, left_brace, right_brace, comma, dot, minus, plus, semicolon, slash, star
% One or two character
% bang, bang_equal, equal, equal_equal, greater, greater_equal, less, less_equal
% Literals
% identifier, string, number
% keywords
% and, class, else, false, fun, for, if, nil, or, print, return, super, this, true, var, while

% Tokens.
tokens(Ts) --> ws, !, tokens_(Ts).

tokens_([]) --> [].
tokens_([T|Ts]) --> token(T), ws, !, tokens_(Ts).

% keyword, identifier, string, number
% token(T) --> alpha_char(C), alnum_chars(Cs), { phrase(keyword(T), [C|Cs]), ! }.
token(T) --> alpha_char(C), alnum_chars(Cs), ({ phrase(keyword(T), [C|Cs]) }, ! '|' { T = id(Cs) }).
token(string(Cs)) --> """", string(Cs), !, """".
token(number(N)) --> number(N).
% Single-character
token('(') --> lparen_char(_).
token(')') --> rparen_char(_).
token('{') --> lbrace_char(_).
token('}') --> rbrace_char(_).
token('.') --> dot_char(_).
token(',') --> comma_char(_).
token(;) --> semicolon_char(_).
token(+) --> plus_char(_).
token(-) --> minus_char(_).
token(*) --> star_char(_).
token(/) --> slash_char(_).
% One or two character
token(\=) --> bang_char(_), equal_char(_).
token(\+) --> bang_char(_).
token(==) --> equal_char(_), equal_char(_).
token(=) --> equal_char(_).
token(=<) --> less_char(_), equal_char(_).
token(<) --> less_char(_).
token(>=) --> greater_char(_), equal_char(_).
token(>) --> greater_char(_).

% Greedy.
ws --> "//", seq(_), "\n", !, ws.
ws --> [C], { member(C, " \t\n") }, ws.
ws --> [].

% Keywords.
keyword(and) --> "and".
keyword(class) --> "class".
keyword(else) --> "else".
keyword(false) --> "false".
keyword(fun) --> "fun".
keyword(for) --> "for".
keyword(if) --> "if".
keyword(nil) --> "nil".
keyword(or) --> "or".
keyword(print) --> "print".
keyword(return) --> "return".
keyword(super) --> "super".
keyword(this) --> "this".
keyword(true) --> "true".
keyword(var) --> "var".
keyword(while) --> "while".
% keyword(id(Cs)) --> seq(Cs). % Hack.

% String.

% Greedy.
string(['"'|Cs]) --> "\\""", string(Cs).
string(['\\'|Cs]) --> "\\\\", string(Cs).
string([C|Cs]) --> [C], { \+ member(C, "\\""") }, string(Cs).
string([]) --> [].

% String.

% Greedy.
number(N) --> digit_chars(Cs0), dot_char(D), digit_chars(Cs1),
    {   append(Cs0, [D|Cs1], Cs),
        catch(number_chars(N, Cs), _, false)
    }.
number(N) --> digit_chars(Cs), { catch(number_chars(N, Cs), _, false) }.

% Characters.

% Greedy.
alnum_chars([C|Cs]) --> alnum_char(C), alnum_chars(Cs).
alnum_chars([]) --> [].

% Greedy.
digit_chars([C|Cs]) --> digit_char(C), digit_chars(Cs).
digit_chars([]) --> [].


alnum_char(C) --> alpha_char(C).
alnum_char(C) --> digit_char(C).

alpha_char('_') --> "_".
alpha_char(C) --> lower_char(C).
alpha_char(C) --> upper_char(C).

digit_char(C) --> [C], { member(C, "0123456789") }.

lower_char(C) --> [C], { member(C, "abcdefghijklmnopqrstuvwxyz") }.
upper_char(C) --> [C], { member(C, "ABCDEFGHIJKLMNOPQRSTUVWXYZ") }.

lparen_char('(') --> "(".
rparen_char(')') --> ")".
lbrace_char('{') --> "{".
rbrace_char('}') --> "}".
dot_char('.') --> ".".
comma_char(',') --> ",".
semicolon_char(;) --> ";".
minus_char(-) --> "-".
plus_char(+) --> "+".

bang_char(!) --> "!".
slash_char(/) --> "/".
star_char(*) --> "*".
equal_char(=) --> "=".
less_char(<) --> "<".
greater_char(<) --> ">".
