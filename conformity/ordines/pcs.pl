:- library("dcg").
:- library("list").
:- library("format").

charset :-
    countall('@charset'(_), N),
    portray_clause(user_error, size(N)),
    findall(C, '@charset'(C), Cs),
    portray_clause(user_output, charset(Cs)),
    false.

'@charset'(Ch) :-
    Os = [squote(true)],
    list_length(Cs0, 6),
    phrase('@@charset', Cs0),
    list_append(["'\\x",Cs0,"\\'."], Cs1),
    catch(term_from_chars(Ch, [], Cs1, _), error(syntax_error(_),_), false),
    term_to_chars(Ch, [], Cs, []),
    \+ list_append("'\\x", _, Cs).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

'@@charset' --> { list_length(Cs, 5) }, "0", map('@@charset', Cs).
'@@charset' --> { list_length(Cs, 4) }, "10", map('@@charset', Cs).

'@@charset'(C) --> [C], { list_element("0123456789abcdef", C) }.
