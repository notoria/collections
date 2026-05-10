:- library("list").


% Small example of an incomplete Forth interpreter.

execute(N, Es0, Es) :-
    integer(N), !,
    Es = [N|Es0].
execute(drop, [_|Es], Es).
execute(swap, [E0,E1|Es], [E1,E0|Es]).
execute(dup, [E|Es], [E,E|Es]).
execute(rot, [E0,E1,E2|Es], [E2,E0,E1|Es]).
execute(+, [E0,E1|Es], [E|Es]) :-
    '$integer_add'(E0, E1, E).
execute(*, [E0,E1|Es], [E|Es]) :-
    '$integer_mul'(E0, E1, E).
execute(., [E|Es], Es) :-
    list_map('$write_atomic'(user_output), [E,' ']).
execute(emit, [E|Es], Es) :-
    char_code(C, E),
    '$write_atomic'(user_output, C).
execute(>, [E0,E1|Es], [E|Es]) :-
    findall(-1, E0 @> E1, [E|_], [0]).
execute(=, [E0,E1|Es], [E|Es]) :-
    findall(-1, E0 @= E1, [E|_], [0]).
execute(<, [E0,E1|Es], [E|Es]) :-
    findall(-1, E0 @< E1, [E|_], [0]).

test :-
    list_foldl(execute, [1,dup], [], [1,1]),
    false.
test :-
    list_foldl(execute, [1,2,+], [], [3]),
    false.
test :-
    \+ list_foldl(execute, [1,2,3,rot], [], [1,3,2]),
    writeq(rot), nl,
    false.
