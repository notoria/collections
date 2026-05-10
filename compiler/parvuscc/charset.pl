:- library("dcg").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    5.2.1 Character sets
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_expansion(bcs, (bcs(C) --> [C])) :-
    list_element([
        "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
        "abcdefghijklmnopqrstuvwxyz",
        "0123456789",
        "!""#%&'()*+,-./:;<=>?[\\]^_{|}~",
        " \t\v\f",
        "\a\b\r\n"
    ], Cs),
    list_element(Cs, C).

bcs.

ecs(C) --> bcs(C).
