:- module(bf, []).

:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(format)).
:- use_module(library(lists)).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

% Parsing.

parse_instr(Ins) --> skip, instr(Ins), skip.

instr([]) --> [].
instr([I|Is]) --> i(I), skip, instr(Is).

i(i(+)) --> "+".
i(i(-)) --> "-".
i(i(>)) --> ">".
i(i(<)) --> "<".
i(i(.)) --> ".".
i(i(',')) --> ",".
i(loop(Is)) --> "[", skip, instr(Is), skip, "]".

skip --> [].
% skip --> [C], { \+ member(C, "+-><.,[]") }, skip.
skip --> [C], { maplist(dif(C), "+-><.,[]") }, skip.

% Interpreter.

create_vm(Instr, S0) :-
    S0 = state(once, 0, Instr, []).

interpreter([i(+)|Instr], S0, S) :-
    S0 = state(Loop, MP, Instr0, Mem0),
    (   select(MP-V0, Mem0, Mem1) ->
        V #= V0 + 1,
        Mem = [MP-V|Mem1]
    ;   V #= 1,
        Mem = [MP-V|Mem0]
    ),
    S1 = state(Loop, MP, Instr0, Mem),
    interpreter(Instr, S1, S).
interpreter([i(-)|Instr], S0, S) :-
    S0 = state(Loop, MP, Instr0, Mem0),
    (   select(MP-V0, Mem0, Mem1) ->
        V #= V0 - 1,
        Mem = [MP-V|Mem1]
    ;   V #= -1,
        Mem = [MP-V|Mem0]
    ),
    S1 = state(Loop, MP, Instr0, Mem),
    interpreter(Instr, S1, S).
interpreter([i(>)|Instr], S0, S) :-
    S0 = state(Loop, MP0, Instr0, Mem),
    MP #= MP0 + 1,
    S1 = state(Loop, MP, Instr0, Mem),
    interpreter(Instr, S1, S).
interpreter([i(<)|Instr], S0, S) :-
    S0 = state(Loop, MP0, Instr0, Mem),
    MP #= MP0 - 1,
    S1 = state(Loop, MP, Instr0, Mem),
    interpreter(Instr, S1, S).
interpreter([i('.')|Instr], S0, S) :-
    S0 = state(_, MP, _, Mem),
    (   select(MP-V, Mem, _) -> true
    ;   V #= 0
    ),
    char_code(Ch, V),
    format("~w", [Ch]),
    % S1 = state(Loop, MP, Instr0, Mem),
    interpreter(Instr, S0, S).
interpreter([loop(LInstr)|Instr], S0, S) :-
    S0 = state(Loop, MP, Instr0, Mem),
    (   select(MP-V, Mem, _), V #\= 0 ->
        LS1 = state(loop, MP, LInstr, Mem),
        interpreter(LInstr, LS1, LS2),
        LS2 = state(_, MP1, _, Mem1),
        S1 = state(Loop, MP1, Instr0, Mem1)
    ;   S1 = state(Loop, MP, Instr0, Mem)
    ),
    interpreter(Instr, S1, S).
interpreter([], S0, S) :-
    (   S0 = state(once, _, _, _) -> S = S0
    ;   S0 = state(loop, MP, Instr, Mem) ->
        (   select(MP-V, Mem, _), V #\= 0 ->
            interpreter(Instr, S0, S)
        ;   S0 = S
        )
    ;   S0 = state(T, _, _, _) ->
        throw(error(domain_error(intruction_type, T), interpreter/3))
    ).
