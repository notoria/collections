:- library("format").
:- library("list").
:- library("pio").
:- include("lexer").
:- include("/tmp/wall_time").

time(G_0) :-
    wall_time(G_0).

q :-
    '$args'(As),
    list_append(_, ["--"|Files], As), !,
    list_element(Files, File),
    once(phrase_from_file(lexer_lazy(lexer_any, Cs), [type(text)], File)),
    time(tokenizer(Cs, Ts)),
    list_map(portray_clause(user_output), Ts),
    false.
