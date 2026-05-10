:- library("dcg").
:- library("list").

% Token type

% Single-character:
%   left_paren, right_paren, left_brace, right_brace, comma, dot, minus, plus, semicolon, slash, star
% One or two character:
%   bang, bang_equal, equal, equal_equal, greater, greater_equal, less, less_equal
% Literals:
%   identifier, string, number
% keywords:
%   and, class, else, false, fun, for, if, nil, or, print, return, super, this, true, var, while

% Tokens.
tokens(Ts) --> ws, !, '@tokens'(Ts).

'@tokens'([]) --> [].
'@tokens'([T|Ts]) --> token(T), ws, !, '@tokens'(Ts).

'@token'(Cs, T) :-
    phrase(keyword(T0), Cs), !,
    T = T0.
'@token'(Cs, id(Cs)).

% keyword, identifier, string, number
% token(T) --> alpha_char(C), alnum_chars(Cs), { phrase(keyword(T), [C|Cs]), ! }.
token(T) -->
    alpha_char(C), alnum_chars(Cs),
    { '@token'([C|Cs], T), ! }.
    % ({ phrase(keyword(T), [C|Cs]) }, ! '|' { T = id([C|Cs]) }).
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
% token(/) --> slash_char(_).
token(/), [D] --> slash_char(C), [D], { dif(C, D) }.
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
ws --> "//", lexer_lazy(lexer_id, _), ("\n" '|' eos), !, ws.
ws --> [C], { list_element(" \t\n", C) }, !, ws.
ws --> [].

eos([], []).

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
% keyword(id(Cs)) --> lexer_lazy(lexer_id, Cs). % Hack.

% String.

% Greedy.
string(['"'|Cs]) --> "\\""", string(Cs).
string(['\\'|Cs]) --> "\\\\", string(Cs).
string([C|Cs]) --> [C], { \+ list_element("\\""", C) }, string(Cs).
string([]) --> [].

% String.

% Greedy.
number(N) --> digit_chars(Cs0), dot_char(D), digit_chars(Cs1),
    {   list_append(Cs0, [D|Cs1], Cs),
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

digit_char(C) --> [C], { list_element("0123456789", C) }.

lower_char(C) --> [C], { list_element("abcdefghijklmnopqrstuvwxyz", C) }.
upper_char(C) --> [C], { list_element("ABCDEFGHIJKLMNOPQRSTUVWXYZ", C) }.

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


% Tools

lexer_id(E) --> [E].

lexer_lazy(_G__1, []) --> [].
lexer_lazy(G__1, [E|Es]) --> call(G__1, E), lexer_lazy(G__1, Es).

lexer_eager(G__1, [E|Es]) --> call(G__1, E), lexer_eager(G__1, Es).
lexer_eager(_G__1, []) --> [].
