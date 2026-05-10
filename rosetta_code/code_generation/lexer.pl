:- module(lexer, []).

:- use_module(library(debug)).
:- use_module(library(format)).
:- use_module(library(dcgs)).
:- use_module(library(charsio), [char_type/2]).
:- use_module(library(lists), [append/2, append/3, length/2]).

% token(Line, Column, Name, option(Value)).

state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

lines([]) --> [].
lines([Ls|Lss]) --> seq(Ls), "\n", !, lines(Lss).
lines([Ls]) --> seq(Ls).

list_last([L0|Ls], L) :-
    list_last_(Ls, L0, L).

list_last_([], L, L).
list_last_([L0|Ls], _, L) :-
    list_last_(Ls, L0, L).

tokens(Text, Ts) :-
    phrase(next_token, [s(Text, 1, 1, [])], [s([], _, _, Ts)]).

next_token --> end_token, !.
next_token --> whitespace_token, !, next_token.
next_token --> comment_token, !, next_token.
next_token --> operator_token, !, next_token.
next_token --> symbol_token, !, next_token.
next_token --> keyword_token, !, next_token.
next_token --> identifier_token, !, next_token.
next_token --> integer_token, !, next_token.
next_token --> string_token, !, next_token.

end_token --> state(s("", _, _, [token(_, _, .)|_])).
end_token --> state(S0, S),
    {   s("", Line, Col, Ts) = S0,
        [T0|_] = Ts,
        T = token(Line, Col, .),
        T0 \= T,
        S = s("", Line, Col, [T|Ts])
    }.

whitespace_token --> state(S0, S),
    {   s([C|Cs], Line0, Col0, Ts) = S0,
        (   C = '\n',
            Line is Line0 + 1,
            Col = 1
        ;   C = ' ',
            Line = Line0,
            Col is Col0 + 1
        ),
        S = s(Cs, Line, Col, Ts)
    }.

comment_token --> state(S0, S),
    {   s(Cs0, Line0, Col0, Ts) = S0,
        append("/*", _, Cs0),
        (   phrase(("/*", seq(Ss0), "*/"), Cs0, Cs) ->
            append(["/*", Ss0, "*/"], Ss),
            phrase(lines(Lss), Ss),
            length(Lss, N),
            (   N =:= 1 ->
                length(Ss, Col1),
                Line = Line0,
                Col is Col0 + Col1
            ;   Line is Line0 + N - 1,
                list_last(Lss, Ls),
                length(Ls, Col1),
                Col is Col1 + 1
            )
        ;   throw(end_of_file_in_comment:Line0:Col0)
        ),
        S = s(Cs, Line, Col, Ts)
    }.

operator_token --> state(S0, S),
    {   s(Cs0, Line, Col0, Ts) = S0,
        phrase(operator(Op), Cs0, Cs),
        length(Cs0, N0),
        length(Cs, N),
        Col is Col0 + N0 - N,
        T = token(Line, Col0, Op),
        S = s(Cs, Line, Col, [T|Ts])
    }.

operator(*) --> "*".
operator(/) --> "/".
operator(mod) --> "%".
operator(+) --> "+".
operator(-) --> "-".
% operator('Op_negate') --> "-". % Syntax analyzer job.
operator(=<) --> "<=".
operator(<) --> "<".
operator(>=) --> ">=".
operator(>) --> ">".
operator(==) --> "==".
operator(=\=) --> "!=".
operator(not) --> "!".
operator(=) --> "=".
operator(and) --> "&&".
operator(or) --> "||".

symbol_token --> state(S0, S),
    {   s(Cs0, Line, Col0, Ts) = S0,
        phrase(symbol(Sym), Cs0, Cs),
        length(Cs0, N0),
        length(Cs, N),
        Col is Col0 + N0 - N,
        T = token(Line, Col0, Sym),
        S = s(Cs, Line, Col, [T|Ts])
    }.

symbol('(') --> "(".
symbol(')') --> ")".
symbol('{') --> "{".
symbol('}') --> "}".
symbol(;) --> ";".
symbol(',') --> ",".

keyword_token --> state(S0, S),
    {   s(Cs0, Line, Col0, Ts) = S0,
        phrase(keyword(Kw), Cs0, Cs),
        length(Cs0, N0),
        length(Cs, N),
        Col is Col0 + N0 - N,
        T = token(Line, Col0, Kw),
        S = s(Cs, Line, Col, [T|Ts])
    }.

keyword(if) --> "if".
keyword(else) --> "else".
keyword(while) --> "while".
keyword(print) --> "print".
keyword(putc) --> "putc".

identifier_token --> state(S0, S),
    {   s(Cs0, Line, Col0, Ts) = S0,
        [C|_] = Cs0,
        char_type(C, alpha),
        phrase(identifier(I), Cs0, Cs),
        I \= [],
        length(Cs0, N0),
        length(Cs, N),
        Col is Col0 + N0 - N,
        T = token(Line, Col0, id(I)),
        S = s(Cs, Line, Col, [T|Ts])
    }.

% Greedy.
identifier([I|Is]) --> [I], { char_type(I, alnum) }, identifier(Is).
identifier([]) --> [].

integer_token --> state(S0, S),
    {   s(Cs0, Line, Col0, Ts) = S0,
        (   phrase(integer_literal(I1), Cs0, Cs),
            I1 \= [],
            [C|_] = Cs,
            (   char_type(C, alpha) ->
                throw(invalid_number:Line:Col0)
            ;   true
            )
        ;   phrase(("'", char_literal(I0), "'"), Cs0, Cs),
            (   I0 = [] ->
                throw(empty_character_constant:Line:Col0)
            ;   I0 = [_, C], C \= (\), C \= 'n' -> % )
                throw(unknown_escape_sequence:Line:Col0)
            ;   true
            ),
            (   I0 = " " ->
                I1 = "32"
            ;   I0 = [C] ->
                append("0'", I0, I1)
            ;   I0 = [_, n] ->
                I1 = "10"
            ;   I0 = [_, \] ->
                I1 = "92"
            )
        ),
        length(Cs0, N0),
        length(Cs, N),
        Col is Col0 + N0 - N,
        number_chars(I, I1),
        T = token(Line, Col0, int(I)),
        S = s(Cs, Line, Col, [T|Ts])
    }.

% Greedy.
integer_literal([I|Is]) -->
    [I],
    { char_type(I, decimal_digit) },
    integer_literal(Is).
integer_literal([]) --> [].

% Greedy.
char_literal(Cs) -->
    [C0],
    (   { char_type(C0, ascii) } ->
        (   { C0 = (\) } ->
            [C1],
            { [C0, C1] = Cs }
        ;   { Cs = [C0] }
        )
    ; { false }
    ).

string_token --> state(S0, S),
    {   s(Cs0, Line, Col0, Ts) = S0,
        append("\"", _, Cs0),
        (   phrase(("\"", string(Str0), "\""), Cs0, Cs) ->
            length(Cs0, N0),
            length(Cs, N),
            Col is Col0 + N0 - N,
            normalize_string(Str0, Str),
            T = token(Line, Col0, str(Str))
        ;   writeq(S0), nl, throw(end_of_comment_while_scanning_string_literal:Line:Col0)
        ),
        S = s(Cs, Line, Col, [T|Ts])
    }.

string([]) --> [].
string([C|Cs]) -->
    [C],
    { C \= '"', char_type(C, ascii) },
    string(Cs).

normalize_string([], []).
normalize_string([C|Cs0], [C|Cs]) :-
    C \= (\),
    normalize_string(Cs0, Cs).
normalize_string([\,C0|Cs0], [C|Cs]) :-
    (   C0 = (\) ->
        C = C0
    ;   C0 = n ->
        C = '\n'
    ),
    normalize_string(Cs0, Cs).

printer(., 'End_of_input').
printer(*, 'Op_multiply').
printer(/, 'Op_divide').
printer(mod, 'Op_mod').
printer(+, 'Op_add').
printer(-, 'Op_subtract').
printer(=<, 'Op_lessequal').
printer(<, 'Op_less').
printer(>=, 'Op_greaterequal').
printer(>, 'Op_greater').
printer(==, 'Op_equal').
printer(=\=, 'Op_notequal').
printer(not, 'Op_not').
printer(=, 'Op_assign').
printer(and, 'Op_and').
printer(or, 'Op_or').
printer('(', 'LeftParen').
printer(')', 'RightParen').
printer('{', 'LeftBrace').
printer('}', 'RightBrace').
printer(;, 'Semicolon').
printer(',', 'Comma').
printer(if, 'Keyword_if').
printer(else, 'Keyword_else').
printer(while, 'Keyword_while').
printer(print, 'Keyword_print').
printer(putc, 'Keyword_putc').
printer(id, 'Identifier').
printer(int, 'Integer').
printer(str, 'String').
