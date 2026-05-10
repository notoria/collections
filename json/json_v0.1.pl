:- use_module(library(debug)).
:- use_module(library(charsio)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

% Specification: https://www.json.org/json-en.html

% This fails: phrase_from_file(json_decoder(J), 'example1.json').
% The library has mistake.

blanks --> [C], { char_type(C, whitespace) }, blanks, *!.
blanks --> [].
% blanks --> [C], { char_type(C, whitespace) }, ( call(eos) | blanks ).
% blanks --> [' '], ( call(eos) | blanks ). % Debugging.
% eos([], []).
% blanks --> [' '], blanks. % Debugging.

json_decoder(J) --> blanks, data_type(J), blanks.

data_type(object(As)) --> object(As), { write(As), nl }, *!.
data_type(array(As)) --> array(As), { write(As), nl }, *!.
data_type(string(Ss)) --> string(Ss), { write(Ss), nl }, *!.
data_type(number(Ns)) --> number(Ns), { write(Ns), nl }, *!.
data_type(boolean(Bs)) --> boolean(Bs), { write(Bs), nl }, *!.
data_type(null("null")) --> null, *!.

% Number.
number(N) --> integer(N1), fraction(N2), exponent(N3), *!,
    { append(N1, N2, N4), append(N4, N3, N) }.
integer([D|Ds]) --> digit(D), { D \= '0' }, digits(Ds), *!.
integer(['-', D|Ds]) --> ['-'], digit(D), { D \= '0' }, digits(Ds), *!.
integer([D]) --> digit(D).
integer(['-', D]) --> ['-'], digit(D).
digits([D|Ds]) --> digit(D), digits(Ds), *!.
digits([D]) --> digit(D).
digit(D) --> [D],
    { char_type(D, decimal_digit) }.
fraction(['.'|Ds]) --> ['.'], *!, digits(Ds).
fraction([]) --> [].
exponent([E|Es]) --> [E], { (E = 'e' ; E = 'E') }, sign(S), digits(Ds), *!,
    { append(S, Ds, Es) }.
exponent([]) --> [].
sign(['-']) --> ['-'], *!.
sign(['+']) --> ['+'], *!.
sign([]) --> [].

% String. % TODO: finish this.
string(Ss) --> ['"'], chars(Ss), ['"'], *!.
% chars(Cs) --> char(Cs0), chars(Cs1), { append(Cs0, Cs1, Cs) }, !.
chars([C|Cs]) --> char(Cs0), chars(Cs1), { append(Cs0, Cs1, [C|Cs]) }, *!.
chars(['\\'|Cs]) --> ['\\'], escape(Cs), *!.
chars([]) --> [].
char([C]) --> [C], { ( char_type(C, alnum) ; C = '_' ) }, *!.
escape([C]) --> [C],
    { member(C, ['"', '\\', '/', 'b', 'f', 'n', 'r', 't']) }, *!.
% escape(C) --> [C], { ... }. % TODO: \u{hex hex hex hex} or something like.

% Boolean.
boolean("false") --> "false".
boolean("true") --> "true".

% Array.
% array(E) --> ['['], blanks, elements(E), blanks, [']'], !.
array([E|Es]) --> ['['], blanks, elements([E|Es]), blanks, [']'], *!.
array([]) --> ['['], blanks, [']'].
elements([E|Es]) --> data_type(E), blanks, [','], blanks, elements(Es), *!.
elements([E]) --> data_type(E).

% Object.
% object(E) --> ['{'], blanks, key_value(E), blanks, ['}'], !.
object([E|Es]) --> ['{'], blanks, key_value([E|Es]), blanks, ['}'], *!.
object([]) --> ['{'], blanks, ['}'].

key_value([string(Key):Value|KVs]) -->
    string(Key), blanks, [':'], blanks, data_type(Value), blanks, [','], blanks, key_value(KVs), *!.
key_value([string(Key):Value]) -->
    string(Key), blanks, [':'], blanks, data_type(Value).

% Null.
null --> "null".
