:- module(bf, []).

:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(format)).
:- use_module(library(lists)).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

create_state(Is, S0) :-
    S0 = s(Is, 0, "", []).

run --> next_instruction.

next_instruction --> state(s([], _, _, _)).
next_instruction --> state(s([I|Is], MP, Is0, Mem), s(Is, MP, Is0, Mem)),
    % { format("next_instruction: ~q\n", [I]) },
    execute(I).

execute(+) --> state(s(Is, MP, Is0, Mem0), s(Is, MP, Is0, Mem)),
    {   (   select(MP-V0, Mem0, Mem1) ->
            V #= V0 + 1,
            Mem = [MP-V|Mem1]
        ;   V #= 1,
            Mem = [MP-V|Mem0]
        )
    },
    next_instruction.
execute(-) --> state(s(Is, MP, Is0, Mem0), s(Is, MP, Is0, Mem)),
    {   (   select(MP-V0, Mem0, Mem1) ->
            V #= V0 - 1,
            Mem = [MP-V|Mem1]
        ;   V #= -1,
            Mem = [MP-V|Mem0]
        )
    },
    next_instruction.
execute(>) --> state(s(Is, MP0, Is0, Mem), s(Is, MP, Is0, Mem)),
    { MP #= MP0 + 1 },
    next_instruction.
execute(<) --> state(s(Is, MP0, Is0, Mem), s(Is, MP, Is0, Mem)),
    { MP #= MP0 - 1 },
    next_instruction.
execute('.') --> state(s(Is, MP, Is0, Mem), s(Is, MP, Is0, Mem)),
    {   (   member(MP-V, Mem) -> nonvar(V), V >= 0
        ;   V #= 0
        ),
        char_code(Ch, V),
        format("~w", [Ch])
    },
    next_instruction.
execute('[') --> state(s(Is1, MP0, Is0, Mem0), s(Is, MP, Is0, Mem)),
    {   (   select(MP0-V, Mem0, _), V #\= 0 ->
            LS0 = s(Is1, MP0, Is1, Mem0),
            phrase(next_instruction, [LS0], [LS]),
            s(_, MP, Is, Mem) = LS  % Questionable hack?
        ;   MP = MP0,
            Mem = Mem0,
            phrase(skip_loop_instructions(0), Is1, Is)
        )
    },
    next_instruction.
execute(']') --> state(s(Is1, MP, Is0, Mem), s(Is, MP, Is2, Mem)),
    {   (   select(MP-V, Mem, _), V #\= 0 ->
            Is = Is0, Is2 = Is0
        ;   Is = "", Is2 = Is1  % Empty string to end execution. Hacky?
        )
    },
    next_instruction.

skip_loop_instructions(N0) --> "[", !, { N is N0 + 1 },
    skip_loop_instructions(N).
skip_loop_instructions(N0) --> "]", { N0 > 0, N is N0 - 1 }, !,
    skip_loop_instructions(N).
skip_loop_instructions(0) --> "]", !.
skip_loop_instructions(N) --> [_], skip_loop_instructions(N).
