% Generate configuration file for `rustfmt`.

%:- include("option").
:- use_module(option).

options(Names0, Options) :-
    options(Options0),
    findall(Name, option(Name, _, _), Names),
    list_map(generate(Names0), Names, Options).

generate(Names0, Name, Name=Value) :-
    list_element(Names0, Name), !,
    option(Name, _, G_1),
    call(G_1, Value).
generate(Names0, Name, Name=Value) :-
    option(Name, Value, _).
