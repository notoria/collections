:- library("dcg").
:- library("list").
:- library("format").
:- op( 200,  fy, +).
:- op(1105, xfy, '|').

% charset("\n!""%'()*+,-./01;Z[\\]_`n{|}").
charset("\n!""%'()*+,-./01;Z[\\]n{|}").

element(_Gs) --> [].
element(Gs) --> { list_element(Gs, G) }, call(G).

tokens(S0) -->
    element([letter(S0),digit(S0),grphc(S0),solo(S0),layout(S0),meta(S0)]).
    % ([] | letter | digit | grphc | solo | layout | meta).

l(_) --> [].
l(S) --> grphc(S).
l(S) --> solo(S).
l(S) --> layout(S).
l(S) --> meta(S).
d(_) --> [].
d(S) --> letter(S).
d(S) --> grphc(S).
d(S) --> solo(S).
d(S) --> layout(S).
d(S) --> meta(S).
g(_) --> [].
g(S) --> letter(S).
g(S) --> digit(S).
g(S) --> solo(S).
g(S) --> layout(S).
g(S) --> meta(S).
s(_) --> [].
s(S) --> letter(S).
s(S) --> digit(S).
s(S) --> grphc(S).
s(S) --> solo(S).
s(S) --> layout(S).
s(S) --> meta(S).
w(_) --> [].
w(S) --> letter(S).
w(S) --> digit(S).
w(S) --> grphc(S).
w(S) --> solo(S).
w(S) --> meta(S).
m(_) --> [].
m(S) --> letter(S).
m(S) --> digit(S).
m(S) --> grphc(S).
m(S) --> solo(S).
m(S) --> layout(S).
m(S) --> meta(S).

letter(S0) -->
    { succ(S, S0) },
    [C], { list_element("n", C) },
    l(S).
    % element([grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | grphc | solo | layout | meta).
digit(S0) -->
    { succ(S, S0) },
    [C], { list_element("01", C) },
    d(S).
    % element([letter(S),grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | grphc | solo | layout | meta).
grphc(S0) -->
    { succ(S, S0) },
    [C], { list_element("-\\.", C) },
    g(S).
    % element([letter(S),digit(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | digit | solo | layout | meta).
solo(S0) -->
    { succ(S, S0) },
    % [C], { list_element("!(),;[]{}|%", C) },
    [C], { list_element("!,;|", C) },
    s(S).
    % element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | digit | grphc | solo | layout | meta).
solo(S0) -->
    { succ(S1, S0), succ(S, S1) },
    "(", s(S), ")".
    % "(", element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]), ")".
solo(S0) -->
    { succ(S1, S0), succ(S, S1) },
    "[", s(S), "]".
    % "[", element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]), "]".
solo(S0) -->
    { succ(S1, S0), succ(S, S1) },
    "{", s(S), "}".
    % "{", element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]), "}".
layout(S0) -->
    { succ(S, S0) },
    "\n",
    w(S).
    % element([letter(S),digit(S),grphc(S),solo(S),meta(S)]).
    % ([] | letter | digit | grphc | solo | meta).
meta(S0) -->
    { succ(S, S0) },
    [C], { list_element("'""", C) },
    m(S).
    % element([letter(S),digit(S),grphc(S),solo(S),layout(S),meta(S)]).
    % ([] | letter | digit | grphc | solo | layout | meta).

test :-
    test(_).

test(N1) :-
    list_length(Cs1, N1),
    call_nth(phrase(tokens(N1), Cs1), Nth),
    % Nth @>= 30241605,
    list_append(Cs1, "\n.", Cs),
    % portray_clause(user_error, N1-Nth-Cs),
    catch(term_from_chars(T, [], Cs, _), error(syntax_error(_),_), false),
    '@test@0'(N1, Nth, T, Ds),
    '@test@1'(N1, Nth, Ds, U),
    \+ variant(T, U),
    portray_clause(user_output, N1-Nth),
    false.

'@test@0'(_, _, T, Ds) :-
    Os = [squote(true),dquote(true),ops(true)],
    term_to_chars(T, Os, Ds, "\n."), !.
'@test@0'(N1, Nth, _, _) :-
    portray_clause(user_output, N1*Nth),
    false.

'@test@1'(_, _, Ds, U) :-
    catch(term_from_chars(U, [], Ds, _), error(syntax_error(_),_), true), !.
'@test@1'(N1, Nth, _, _) :-
    portray_clause(user_output, N1+Nth),
    false.

% =time -p ordines -t halt -l solo -g 'test(5)' 2> log_chars.pl 1> log_ordines.pl
