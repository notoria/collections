:- use_module(library(debug)).
:- use_module(library(dcgs)).

% Greedy.
ws --> [C], { member(C, " \t\n") }, ws.
ws --> [].

tokens(Ts) --> ws, tokens_(Ts).

tokens_([T|Ts]) --> token(T), ws, !, tokens_(Ts).
tokens_([]) --> [].

token(mul) --> mul, !.
token(mod) --> mod, !.
token(add) --> add, !.
token(sub) --> sub, !.
token(le) --> le, !.
token(lt) --> lt, !.
token(ge) --> ge, !.
token(gt) --> gt, !.
token(eq) --> eq, !.
token(assign) --> assign, !.
token(lparen) --> lparen, !.
token(rparen) --> rparen, !.
token(lbrace) --> lbrace, !.
token(rbrace) --> rbrace, !.
token(int(N)) --> integer(N), !.
token(T) --> identifier(Cs), { phrase(kw(T), Cs) }, !.
% token(str(Cs)) --> string(Cs).

identifier([C|Cs]) --> alpha_char(C), alnum_chars(Cs).

integer(N) --> digit_chars(Cs), { number_chars(N, Cs) }.

kw(let) --> "let".
kw(fun) --> "fun".
kw(loop) --> "loop".
kw(if) --> "if".
kw(else) --> "else".
kw(bool) --> "bool".
kw(true) --> "true".
kw(false) --> "false".
kw(id(Cs)) --> seq(Cs).

mul --> "*".
mod --> "%".
add --> "+".
sub --> "-".
le --> "<=".
lt --> "<".
ge --> ">=".
gt --> ">".
eq --> "==".
assign --> "=".
lparen --> "(".
rparen --> ")".
lbrace --> "{".
rbrace --> "}".

% Greedy.
alnum_chars([C|Cs]) --> alnum_char(C), alnum_chars(Cs).
alnum_chars([]).

digit_chars([C|Cs]) --> digit_char(C), digit_chars(Cs).
digit_chars([]).

alnum_char(C) --> alpha_char(C).
alnum_char(C) --> digit_char(C).

alpha_char(C) --> lower_char(C).
alpha_char(C) --> upper_char(C).

lower_char(C) --> [C], { member(C, "abcdefghijklmnopqrstuvwxz") }.
upper_char(C) --> [C], { member(C, "ABCDEFGHIJKLMNOPQRSTUVWXZ") }.
digit_char(C) --> [C], { member(C, "0123456789") }.
