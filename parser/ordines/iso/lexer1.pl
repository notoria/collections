:- library("dcg").
:- library("list").

% Interesting exercise/demo but useless since it doesn't throw error.


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

/*
     0. Start --> Token
     1. Token --> Layout
     2. Token --> Comment
     3. Token --> Variable
     4. Token --> Integer
     5. Token --> Atom
     6. Token --> DoubleQuotedList
     7. Token --> Open
     8. Token --> Close
    10. Token --> OpenList
    11. Token --> CloseList
    12. Token --> OpenCurly
    13. Token --> CloseCurly
    14. Token --> HtSep
    15. Token --> Comma
    16. Token --> End
*/

% phrase(token(T), Cs0, Cs)
token(T, Cs0, Cs) :-
    phrase('@token'(T), [s(Cs0,Es0,Es0,[])], [s(Cs,Es,Es,[])]).

reduce(F) --> state(s(Cs,Es0,[],[]), s(Cs,Es,Es,[T])),
    { '@reduce'(F, Es0, T) }.

'@reduce'(layout, Cs, layout(Cs)).
'@reduce'(comment, Cs, comment(Cs)).
'@reduce'(integer, Cs, integer(Cs)).
'@reduce'(atom, Cs, atom(Cs)).
'@reduce'(double_quoted_list, Cs, double_quoted_list(Cs)).
'@reduce'(open, "(", open).
'@reduce'(close, ")", close).
'@reduce'(open_list, "[", open_list).
'@reduce'(close_list, "]", close_list).
'@reduce'(open_curly, "{", open_curly).
'@reduce'(close_curly, "}", close_curly).
'@reduce'(ht_sep, "|", ht_sep).
'@reduce'(comma, ",", comma).
'@reduce'(end, ".", end).

shift(C) --> state(s([C|Cs0],[C|Es],Es0,T), s(Cs0,Es,Es0,T)).

lookahead(C) --> state(s(Cs,_,_)), { lookahead(Cs, C) }.
% lookahead(char(C)) --> state(s([C|_],_,_)).
% lookahead(none) --> state(s([],_,_)).

lookahead([], none).
lookahead([C|_], char(C)).

eos --> state(s([],_,_)).

accept(T) --> state(s(Cs0,Cs,Cs,[T]), s(Cs0,Cs,Cs,[])).

/*
    Start --> .Token
    Token --> .Layout
    Token --> .Comment
    Token --> .Variable
    Token --> .Integer
    Token --> .Atom
    Token --> .DoubleQuotedList
    Token --> .Open
    Token --> .Close
    Token --> .OpenList
    Token --> .CloseList
    Token --> .OpenCurly
    Token --> .CloseCurly
    Token --> .HtSep
    Token --> .Comma
    Token --> .End
*/
'@token'(T) --> shift(C), { layout_char(C) }, s01, s00(T).
'@token'(T) --> shift('%'), s02, s00(T).
'@token'(T) --> shift('/'), s03, s00(T).
'@token'(T) --> shift('_'), s04, s00(T).
'@token'(T) --> shift(C), { capital_letter_char(C) }, s04, s00(T).
'@token'(T) --> shift(C), { decimal_digit_char(C) }, s05, s00(T).
'@token'(T) --> shift(C), { small_letter_char(C) }, s06, s00(T).
'@token'(T) --> shift(C), { dif(C, '.'), graphic_token_char(C) }, s07, s00(T).
'@token'(T) --> shift(''''), s08, s00(T).
'@token'(T) --> shift(';'), s09, s00(T).
'@token'(T) --> shift('!'), s10, s00(T).
'@token'(T) --> shift('"'), s11, s00(T).
'@token'(T) --> shift('('), s12, s00(T).
'@token'(T) --> shift(')'), s13, s00(T).
'@token'(T) --> shift('['), s14, s00(T).
'@token'(T) --> shift(']'), s15, s00(T).
'@token'(T) --> shift('{'), s16, s00(T).
'@token'(T) --> shift('}'), s17, s00(T).
'@token'(T) --> shift('|'), s18, s00(T).
'@token'(T) --> shift(','), s19, s00(T).
'@token'(T) --> shift('.'), s20, s00(T).

/*
    Start --> Token.
    Token --> Layout.
    Token --> Comment.
    Token --> Variable.
    Token --> Integer.
    Token --> Atom.
    Token --> DoubleQuotedList.
    Token --> Open.
    Token --> Close.
    Token --> OpenList.
    Token --> CloseList.
    Token --> OpenCurly.
    Token --> CloseCurly.
    Token --> HtSep.
    Token --> Comma.
    Token --> End.
*/
s00(T) --> accept(T).

/*
    Token --> Layout
*/
s01 --> lookahead(C), { s01(C) }, reduce(layout).
s01 --> shift(C), { layout_char(C) }, s01.

s01(none).
s01(char(C)) :-
    atom(C),
    \+ layout_char(C).

/*
    Token --> Comment
    Comment --> SingleLineComment
*/
s02 --> shift('\n'), reduce(comment).
s02 --> shift(C), { dif(C, '\n') }, s02.

/*
    Token --> Comment
    Token --> Atom
    Atom --> Graphic
    Comment --> BracketedComment
*/
s03 --> shift('*'), s21.
s03 --> lookahead(C), { dif(C, char('*')) }, s22.

/*
    Token --> Variable
*/
s04 --> lookahead(C), { s04(C) }, reduce(variable).
s04 --> shift(C), { alphanumeric_char(C) }, s04.

s04(none).
s04(char(C)) :-
    atom(C),
    \+ alphanumeric_char(C).

/*
    Token --> Integer
*/
s05 --> lookahead(C), { s05(C) }, reduce(integer).
s05 --> shift(C), { decimal_digit_char(C) }, s05.

s05(none).
s05(char(C)) :-
    atom(C),
    \+ decimal_digit_char(C).

/*
    Token --> Atom
    Atom --> LetterDigit
*/
s06 --> { false }.

/*
    Token --> Atom
    Atom --> Graphic
*/
s07 --> lookahead(C), { s07(C) }, reduce(atom).
s07 --> shift(C), { graphic_token_char(C) }, s07.

s07(none).
s07(char(C)) :-
    atom(C),
    \+ graphic_token_char(C).

/*
    Token --> Atom
    Atom --> quoted
*/
s08 --> { false }.

/*
    Token --> Atom
    Atom --> Semicolon
*/
s09 --> reduce(atom).

/*
    Token --> Atom
    Atom --> Cut
*/
s10 --> reduce(atom).

/*
    Token --> DoubleQuotedList
*/
s11 --> { false }.

/*
    Token --> Open.
*/
s12 --> reduce(open).

/*
    Token --> Close.
*/
s13 --> reduce(close).

/*
    Token --> OpenList.
*/
s14 --> reduce(open_list).

/*
    Token --> CloseList.
*/
s15 --> reduce(close_list).

/*
    Token --> OpenCurly.
*/
s16 --> reduce(open_curly).

/*
    Token --> CloseCurly.
*/
s17 --> reduce(close_curly).

/*
    Token --> HtSep.
*/
s18 --> reduce(ht_sep).

/*
    Token --> Comma.
*/
s19 --> reduce(comma).

/*
    Token --> End.
*/
s20 --> lookahead(none), reduce(end).
s20 --> lookahead(char(C)), { layout_char(C) }, reduce(end).
s20 --> lookahead(char(C)), { end_line_comment_char(C) }, reduce(end).
s20 --> lookahead(char(C)), { s20(C) }, s07.

s20(C) :-
    \+ layout_char(C),
    \+ end_line_comment_char(C).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(layout_char) -->
    findall(layout_char(C), list_element("\t\n ", C)).

layout_char.

term_expansion(capital_letter_char) -->
    { Cs = "ABCDEFGHIJKLMNKOPQRSTUVWXYZ" },
    findall(capital_letter_char(C), list_element(Cs, C)).

capital_letter_char.

term_expansion(small_letter_char) -->
    { Cs = "abcdefghijklmnkopqrstuvwxyz" },
    findall(small_letter_char(C), list_element(Cs, C)).

small_letter_char.

term_expansion(decimal_digit_char) -->
    { Cs = "0123456789" },
    findall(decimal_digit_char(C), list_element(Cs, C)).

decimal_digit_char.

term_expansion(graphic_token_char) -->
    { Cs = "#$&*+-./:<=>?@\\^~" },
    findall(graphic_token_char(C), list_element(Cs, C)).

graphic_token_char.

term_expansion(graphic_char) -->
    { Cs = "#$&*+-./:<=>?@^~" },
    findall(graphic_char(C), list_element(Cs, C)).

graphic_char.



/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Other.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

s --> ".", s(unk, 1).
s --> "/", s(unk, 0).
s --> "%", s(sc, 0).
s --> [C], { small_letter_char(C) }, s(unk, 2).
s --> "_", s(unk, 3).
s --> [C], { capital_letter_char(C) }, s(unk, 3).
s --> [C], { decimal_digit_char(C) }, s(unk, 4).

peek(C), [C] --> [C].

s(unk, 0) --> "*", s(bc, 0).
s(unk, 0) --> [C], { dif(C, '*') }, s(gt, 0).
s(unk, 1) --> eos, reduce(end).
s(unk, 1), [C] --> [C], { layout_char(C) }, reduce(end).
s(unk, 1), "%" --> "%", reduce(end).
s(unk, 1) --> [C], { atom(C), \+ layout_char(C), dif(C, '%') }, s(gt, 0).
s(unk, 2) --> s(n, 0).
s(unk, 3) --> s(v, 0).
s(unk, 4) --> s(d, 0).

s(gt, 0) --> [C], { graphic_token_char(C) }, s(gt, 0).
s(gt, 0) --> eos, reduce(graphic).
s(gt, 0), [C] --> [C], { atom(C), \+ graphic_token_char(C) }, reduce(graphic).

s(bc, 0) --> "*", s(bc, 1).
s(bc, 0), [C] --> [C], { dif(C, '*') }, s(bc, 0).

s(bc, 1) --> "/", reduce(bc).
s(bc, 1), [C] --> [C], { dif(C, '/') }, s(bc, 0).

s(sc, 0) --> "\n", reduce(sc).
s(sc, 0), [C] --> [C], { dif(C, '\n') }, s(sc, 0).

s(n, 0) --> eos, reduce(named).
s(n, 0), [C] --> [C], { atom(C), \+ alphanumeric_char(C) }, reduce(named).

s(v, 0) --> eos, reduce(variable).
s(v, 0), [C] --> [C], { atom(C), \+ alphanumeric_char(C) }, reduce(variable).

s(d, 0) --> eos, reduce(decimal).
s(d, 0), [C] --> [C], { atom(C), \+ decimal_digit_char(C) }, reduce(decimal).


% reduce(_) --> [].

% char(C) --> graphic_char(C).
% char(C) --> alphanumeric_char(C).
% char(C) --> solo_char(C).
% char(C) --> layout_char(C).
% char(C) --> meta_char(C).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Consumer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% eos([], []).
% % eos --> call(eos_).
% 
% token_lazy(_G__1, []) --> [].
% token_lazy(G__1, [E|Es]) --> call(G__1, E), token_lazy(G__1, Es).
% 
% token_eager(G__1, [E|Es]) --> call(G__1, E), token_eager(G__1, Es).
% token_eager(_G__1, []) --> [].
% 
% token_any(E) --> [E].
