:- module(vm, []).

:- use_module(library(debug)).
:- use_module(library(format)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(lists)).
/*
:- use_module(library(lists), [
    append/2,
    append/3,
    length/2,
    maplist/2,
    member/2,
    nth0/3
]).
*/

/*
The stack grows.

Instructions:
    store [i] --> push to the stack the value s[i].
    fetch [i] --> store on the stack at i the last value.
    push n --> push to the stack the constant n.
    add --> add s[0], s[1], s[0]; pop // src0, src1, dst0
    sub --> sub s[0], s[1], s[0]; pop
    mul --> mul s[0], s[1], s[0]; pop
    div --> div s[0], s[1], s[0]; pop
    mod --> mod s[0], s[1], s[0]; pop
    lt --> lt s[0], s[1], s[0]; pop
    gt --> gt s[0], s[1], s[0]; pop
    le --> le s[0], s[1], s[0]; pop
    ge --> ge s[0], s[1], s[0]; pop
    eq --> eq s[0], s[1], s[0]; pop
    ne --> ne s[0], s[1], s[0]; pop
    and --> and s[0], s[1], s[0]; pop
    or --> or s[0], s[1], s[0]; pop
    neg --> neg s[0], s[0]
    not --> not s[0], s[0]
    jmp n --> PC += n
    jz --> if s[0] == 0 then jump
    prtc --> print s[0]; pop
    prts --> print s[0], s[0] contains the reference to the string, pop
    prti --> print s[0]; pop
    halt --> halt the machine.
*/

state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

run --> state(S0, S),
    {   s(Is0, [I|Is], Stack, Ss) = S0,
        S = s(Is0, Is, Stack, Ss)
    },
    % { format("Next instruction: ~q ~q\n", [I, Stack]) },
    execute(I).

execute(fetch(N0)) --> state(S0, S),
    {   s(Is0, Is, Stack, Ss) = S0,
        length(Stack, L),
        N is L - 1 - N0,
        nth0(N, Stack, T),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(store(N0)) --> state(S0, S),
    {   s(Is0, Is, [T0|Stack0], Ss) = S0,
        % length(Stack0, L0), % Unexpected bug.
        length(Stack0, L),
        N is L - 1 - N0,
        length(Stack1, N),
        append(Stack1, [_|Stack2], Stack0),
        append(Stack1, [T0|Stack2], Stack),
        S = s(Is0, Is, Stack, Ss)
    },
    run.
execute(push(N)) --> state(S0, S),
    {   s(Is0, Is, Stack, Ss) = S0,
        S = s(Is0, Is, [N|Stack], Ss)
    },
    run.
execute(add) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        T is T0 + T1,
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(sub) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        T is T0 - T1,
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(mul) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        T is T0 * T1,
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(div) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        T is T0 // T1,
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(mod) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        T is T0 mod T1,
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(lt) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        (   T0 < T1 ->
            T = 1
        ;   T = 0
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(gt) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        (   T0 > T1 ->
            T = 1
        ;   T = 0
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(le) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        (   T0 =< T1 ->
            T = 1
        ;   T = 0
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(ge) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        (   T0 >= T1 ->
            T = 1
        ;   T = 0
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(ne) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        (   T0 =\= T1 ->
            T = 1
        ;   T = 0
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(and) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        (   T0 =\= 0, T1 =\= 0 ->
            T = 1
        ;   T = 0
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(or) --> state(S0, S),
    {   s(Is0, Is, [T1, T0|Stack], Ss) = S0,
        (   ( T0 =\= 0 ; T1 =\= 0 ) ->
            T = 1
        ;   T = 0
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(neg) --> state(S0, S),
    {   s(Is0, Is, [T0|Stack], Ss) = S0,
        T is -T0,
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(not) --> state(S0, S),
    {   s(Is0, Is, [T0|Stack], Ss) = S0,
        (   ( T0 =\= 0 ) ->
            T = 0
        ;   T = 1
        ),
        S = s(Is0, Is, [T|Stack], Ss)
    },
    run.
execute(jmp(N)) --> state(S0, S),
    {   s(Is0, Is1, Stack, Ss) = S0,
        (   N >= 0 ->
            length(Js, N),
            append(Js, Is, Is1)
        ;   length(Is0, L0),
            length(Is1, L1),
            L is L0 - L1, % Current position.
            M is L + N - 1,
            length(Js, M),
            append(Js, Is, Is0)
        ),
        S = s(Is0, Is, Stack, Ss)
    },
    run.
execute(jz(N)) --> state(S0, S),
    {   s(Is0, Is1, [T0|Stack], Ss) = S0,
        (   T0 =\= 0 ->
            Is = Is1
        ;   (   N >= 0 ->
                length(Js, N),
                append(Js, Is, Is1)
            ;   length(Is0, L0),
                length(Is1, L1),
                L is L0 - L1, % Current position.
                M is L + N - 1,
                length(Js, M),
                append(Js, Is, Is0)
            )
        ),
        S = s(Is0, Is, Stack, Ss)
    },
    run.
execute(prtc) --> state(S0, S),
    {   s(Is0, Is, [T0|Stack], Ss) = S0,
        char_code(C, T0),
        write(C),
        S = s(Is0, Is, Stack, Ss)
    },
    run.
execute(prts) --> state(S0, S),
    {   s(Is0, Is, [T0|Stack], Ss) = S0,
        nth0(T0, Ss, Str),
        maplist(write, Str),
        S = s(Is0, Is, Stack, Ss)
    },
    run.
execute(prti) --> state(S0, S),
    {   s(Is0, Is, [T0|Stack], Ss) = S0,
        write(T0),
        S = s(Is0, Is, Stack, Ss)
    },
    run.
execute(halt) --> state(_).
