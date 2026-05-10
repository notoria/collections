:- library("dcg").
:- library("list").
:- op( 150,  fx, @).
:- op( 150,  fx, $).
:- op( 150,  fx, #).


id(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


ri(@A) -->
    { atom_chars(A, Cs) },
    map(id, Cs).
ri($A) -->
    { atom_chars(A, Cs) },
    map(id, Cs).
ri(#I) -->
    { number_chars(I, Cs) },
    map(id, Cs).

label(L) --> map(id, L), ":\n".

instr(I) --> "  ", '@instr'(I), "\n".

'@instr'(push(R)) --> "push ", ri(R).
'@instr'(copy(R,R0)) --> "mov ", ri(R), ", ", ri(R0).
'@instr'(add(R,R0)) --> "add ", ri(R), ", ", ri(R0). % R += R0
'@instr'(sub(R,R0)) --> "sub ", ri(R), ", ", ri(R0). % R -= R0
'@instr'(mul(R,R0)) --> "imul ", ri(R), ", ", ri(R0). % R *= R0
'@instr'(return) --> "ret".
% '@instr'(branch) --> "jmp".
'@instr'(branch(L)) --> "jmp", map(id, L).
'@instr'(call(L)) --> "call", map(id, L).
'@instr'(syscall) --> "syscall".
'@instr'(label(L)) --> ".", map(id, L), ":".

code("exit", [
    copy(@rdi, #0),
    copy(@rax, $'SYS_exit'),
    syscall
]).

test :-
    code(L, Is),
    phrase(
        ("%include \"syscall.S\"\n\n", label(L), map(instr, Is)),
        Cs
    ),
    list_map('$stream_put'(char, stream(1)), Cs),
    '$stream_flush'(stream(1)).
