:- library("list").
:- include("blc").
:- include("krivine").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Interpreter.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

get_chars(Cs0) :-
    '$stream_get'(char, stream(0), C), !,
    [C|Cs] = Cs0,
    get_chars(Cs).
get_chars([]).

encode('0', l(a(a(v(0),l(l(v(1)))),E)), E).
encode('1', l(a(a(v(0),l(l(v(0)))),E)), E).

decode(l(l(v(1))), '0').
decode(l(l(v(0))), '1').

machine(E0) :-
    krivine(a(E0,l(l(v(1)))), E1),
    blc_nor(E1, E2),
    krivine(a(E0,l(l(v(0)))), E3),
    once(decode(E2, C)),
    '$stream_put'(char, stream(1), C), '$stream_flush'(stream(1)),
    machine(E3).

interpret :-
    Nil = l(l(v(0))),
    get_chars(Cs0),
    % findall(C, '$stream_get'(char, stream(0), C), Cs),
    phrase(blc_expr(E0), Cs0, Cs1),
    list_foldl(encode, Cs1, A0, Nil),
    krivine(a(E0,A0), E),
    machine(E),
    false.
interpret :-
    halt.
