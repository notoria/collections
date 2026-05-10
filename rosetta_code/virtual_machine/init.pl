:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

:- use_module(vm).

test :-
    Code = [
        push(1),
        store(0),
        fetch(0),
        push(10),
        lt,
        jz(12),
        push(0),
        prts,
        fetch(0),
        prti,
        push(1),
        prts,
        fetch(0),
        push(1),
        add,
        store(0),
        jmp(-14),
        halt
    ],
    S0 = s(Code, Code, [0], ["count is: ", "\n"]),
    phrase(vm:run, [S0], [S]),
    format("Final state: ~q\n", [S]).
