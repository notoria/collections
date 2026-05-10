:- use_module(library(debug)).
:- use_module(library(charsio)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

% The Y-Combinator.
%?- phrase(term(T), "\\f.(\\r.(f (r r)) \\s.(f (r r)))").


% Greedy.
ws --> [C], { char_type(C, whitespace) }, !, ws.
ws --> [].

oper(+) --> "+".
oper(-) --> "-".
oper(*) --> "*".
oper(/) --> "/".
oper('%') --> "%".
oper(&) --> "&".
oper('|') --> "|".
oper(^) --> "^".
oper(<<) --> "<<".
oper(>>) --> ">>".
oper(<) --> "<".
oper(=<) --> "<=".
oper(>) --> ">".
oper(>=) --> ">=".
oper(==) --> "=".
oper(\=) --> "!=".

term(lambda(Cs, T)) -->
    "\\", ws, term(var(Cs)), ws, ".", ws, term(T).
term(application(T0, T1)) --> "(", ws, term(T0), " ", ws, term(T1), ws, ")".
term(operator(O, T0, T1)) -->
    "(", ws, oper(O), ws, term(T0), " ", ws, term(T1), ws, ")".
term(constructor(Cs, Ts)) -->
    "(", ws, seq(Cs),
    {   [C0|Cs0] = Cs, char_type(C0, alphabetic), char_type(C0, upper),
        \+ (member(C, Cs0), \+ char_type(C, alphanumeric)),
        \+ (member(C, Cs), char_type(C, whitespace))
    },
    terms(Ts), ws,
    ")".
term(number(N)) --> seq(Cs), { catch(number_chars(N, Cs), _, false) }.
term(let(Cs, T0, T1)) -->
    "let", ws, seq(Cs), ws, "=", ws, term(T0), ws, ";", ws, term(T1).
term(var(Cs)) -->
    seq(Cs),
    {   [C0|Cs0] = Cs,
        (char_type(C0, alphabetic), char_type(C0, lower) ; C0 = '_'),
        \+ (member(C, Cs0), \+ char_type(C, alphanumeric)),
        \+ (member(C, Cs), char_type(C, whitespace))
    }.

terms([]) --> [].
terms([T|Ts]) --> " ", ws, term(T), terms(Ts).

rule(rule(T0, T1)) --> term(T0), ws, "=", ws, term(T1).
