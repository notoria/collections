:- use_module(library(charsio)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(lists)).

ws --> [].
ws --> [C], { char_type(C, whitespace) }, ws.

... --> [].
... --> [_], ... .

% Number.
number(N) --> integer(N1), fraction(N2), exponent(N3), !,
    { append(N1, N2, N4), append(N4, N3, N) }.
integer([D|Ds]) --> digit(D), { D \= '0' }, digits(Ds), !.
integer(['-', D|Ds]) --> ['-'], digit(D), { D \= '0' }, digits(Ds), !.
integer([D]) --> digit(D).
integer(['-', D]) --> ['-'], digit(D).
digits([D|Ds]) --> digit(D), digits(Ds), !.
digits([D]) --> digit(D).
digit(D) --> [D],
    { char_type(D, decimal_digit) }.
    % { member(D, "0123456789") }.
fraction(['.'|Ds]) --> ['.'], digits(Ds), !.
fraction([]) --> [].
exponent([E|Es]) --> [E], sign(S), digits(Ds),
    { (E = 'e' ; E = 'E'), append(S, Ds, Es) }, !.
exponent([]) --> [].
sign(['-']) --> ['-'], !.
sign(['+']) --> ['+'], !.
sign([]) --> [].

% String. % TODO: finish this.
string(Ss) --> ['"'], chars(Ss), ['"'], !.
% chars(Cs) --> char(Cs0), chars(Cs1), { append(Cs0, Cs1, Cs) }, !.
chars([C|Cs]) --> char(Cs0), chars(Cs1), { append(Cs0, Cs1, [C|Cs]) }, !.
chars(['\\'|Cs]) --> ['\\'], escape(Cs), !.
chars([]) --> [].
char([C]) --> [C], { ( char_type(C, alnum) ; C = '_' ) }, !.
escape([C]) --> [C],
    { member(C, ['"', '\\', '/', 'b', 'f', 'n', 'r', 't']) }, !.
% escape(C) --> [C], { ... }. % TODO: \u{hex hex hex hex} or something like.

within_quote([]) --> [].
within_quote(['\''|As]) --> ['\\', '\''], within_quote(As).
within_quote([A|As]) --> [A], { A \= '\'' }, within_quote(As).

% alnum([V]) --> [V], { char_type(V, alnum) }.
alnum([V|Vs]) --> [V], { char_type(V, alnum) }, alnum(Vs), !. % Committing.
alnum([]) --> [].

graphic([A|As]) --> [A], { char_type(A, graphic) }, graphic(As), !. % Committing.
graphic([A]), [B] --> [A, B],
    { char_type(A, graphic), \+ char_type(B, layout) }.
graphic([A]), [] --> [A],
    { char_type(A, graphic) }.


bracketed_comment --> [C], { C \= (*) }, bracketed_comment.
bracketed_comment --> ['*', B], { B \= (/) }, bracketed_comment.
bracketed_comment --> [].

for_single_line_comment --> [C], { dif(C, '\n') }, for_single_line_comment.
for_single_line_comment --> [].

comment --> "/*", bracketed_comment, "*/".
comment --> "%", for_single_line_comment, "\n".
comment, [] --> "%", for_single_line_comment, []. % This doesn't work.

layout_char --> [A], { char_type(A, layout) }, layout_char.
layout_char --> [A], { char_type(A, layout) }.

% layout_text --> (layout_char | comment), layout_text, ! | "").
layout_text --> layout_char, layout_text.
layout_text, [] --> layout_char.
layout_text --> comment, layout_text.

% Constant
constant(atom("!")) --> "!".
constant(atom(";")) --> ";".
constant(atom("''")) --> "''".
constant(atom([A0, A1|As])) --> "'", within_quote([A0, A1|As]), "'".
constant(atom(As)) --> graphic(As).
constant(atom([A|As])) --> [A], { char_type(A, lower) }, alnum(As).
constant(char(C)) --> "'", within_quote([C]), "'".
constant(empty_list) --> "[]".
% Fixnum, Integer, Float. Not rational.
constant(number(C)) --> number(C).
constant(string(C)) --> string(C).

% Var
var([V|Vs]) --> [V], { char_type(V, upper) }, alnum(Vs).
var(['_'|Vs]) --> "_", alnum(Vs).



% Constant:
% Atom(ClauseName, Option<SharedOpDesc>)
% Char(char)
% EmptyList
% Fixnum(isize)
% Integer(Integer)
% Rational(Rational)
% Float(OrderedFloat<f64>)
% String(String)
% Usize(usize)

token(constant(C)) --> layout_text, constant(C).
% Atom = String
% Var(Atom)
token(variable(A)) --> var(A).
token(open) --> layout_text, "(".
token(open_ct) --> "(".
token(close) --> ("" | layout_text), ")".
token(open_list) --> ("" | layout_text), "[".
token(close_list) --> ("" | layout_text), "]".
token(open_curly) --> ("" | layout_text), "{".
token(close_curly) --> ("" | layout_text), "}".
token(head_tail_separator) --> ("" | layout_text), "|".
token(comma) --> ("" | layout_text), ",".
% token(end), [L] --> ".", [L], !, { L == '%' ; char_type(L, layout) }.
token(end) --> ("" | layout_text), ".".

% terms([T]) --> token(T).
term([]) --> [].
term([T|Ts]) --> token(T), term(Ts).

read_term(Ts) --> term(Ts1), token(end), { append(Ts1, [end], Ts) }.
