:- library("avlt").
:- library("dcg").
:- library("list").
:- library("pio").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compiler
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% emit(I, S0, S) -->
%     { portray_clause(user_error, [I,S0,S]), false }.
emit('+', S, S) -->
    "    ", "add", " byte [rbx]", ", 0x1", "\n".
emit('-', S, S) -->
    "    ", "sub", " byte [rbx]", ", 0x1", "\n".
emit('>', S, S) -->
    "    ", "add", " rbx", ", 0x1", "\n".
emit('<', S, S) -->
    "    ", "sub", " rbx", ", 0x1", "\n".
emit(',', S, S) -->
    "    ", "mov", " rdx", ", 0x1", "\n", % len
    "    ", "mov", " rsi", ", rbx", "\n", % address
    "    ", "mov", " rdi", ", 0x0", "\n", % stdin
    "    ", "mov", " rax", ", 0x0", "\n", % sys_read
    "    ", "syscall", "\n".
emit('.', S, S) -->
    "    ", "mov", " rdx", ", 0x1", "\n", % len
    "    ", "mov", " rsi", ", rbx", "\n", % address
    "    ", "mov", " rdi", ", 0x1", "\n", % stdout
    "    ", "mov", " rax", ", 0x1", "\n", % sys_write
    "    ", "syscall", "\n".
emit([], S, S) -->
    { number_chars(S, Cs) },
    ".B", map(identity, Cs), ":", "\n",
    "    ", "cmp", " byte [rbx]", ", 0x0", "\n",
    "    ", "jz", " .E", map(identity, Cs), "\n",
    "    ", "jmp", " .B", map(identity, Cs), "\n",
    ".E", map(identity, Cs), ":", "\n".
emit([I|Is], S0, S) -->
    { number_chars(S0, Cs), succ(S0, S1) },
    ".B", map(identity, Cs), ":", "\n",
    "    ", "cmp", " byte [rbx]", ", 0x0", "\n",
    "    ", "jz", " .E", map(identity, Cs), "\n",
    foldl(emit, [I|Is], S1, S),
    "    ", "jmp", " ", ".B", map(identity, Cs), "\n",
    ".E", map(identity, Cs), ":", "\n".

emit_main(Is) -->
    "main", ":", "\n",
    "    ", "cld", "\n",
    "    ", "push", " rbp", "\n",
    "    ", "mov", " rbp", ", rsp", "\n",
    "    ", "mov", " rcx", ", 30000", "\n",
    "    ", "sub", " rsp", ", rcx", "\n",
    "    ", "mov", " rax", ", 0x0", "\n",
    "    ", "mov", " rdi", ", rsp", "\n",
    "    ", "rep", " stosb", "\n",
    "    ", "mov", " rbx", ", rsp", "\n",
    foldl(emit, Is, 0, _), "\n",
    "    ", "movzx", " rax", ", byte [rbx]", "\n",
    "    ", "mov", " rsp", ", rbp", "\n",
    "    ", "pop", " rbp", "\n",
    "    ", "ret", "\n".

emit_start --> "\
section .text\n\
\n\
global _start\n\
_start:\n\
    call main\n\
    mov rdi, rax\n\
    mov rax, 0x3c\n\
    syscall\n\
\n\
".

emit(Is) -->
    emit_start,
    emit_main(Is).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Interpreter
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

load(index(Z))  --> state(s(Z,_)).
load(memory(Z)) --> state(s(_,Z)).

store(index(A))  --> state(s(_,B), s(A,B)).
store(memory(B)) --> state(s(A,_), s(A,B)).

machine -->
    load(index(0)),
    load(memory(Ms)),
    { avlt_empty(Ms) }.

% execute(I) -->
%     state(S),
%     { writeq([I,S]), nl, false }.
execute(+) -->
    load(index(M)),
    load(memory(Ms0)),
    {   avlt_search(Ms0, M, V0),
        '$integer_add'(1, V0, V),
        avlt_insert(M, V, Ms0, Ms)
    }, !,
    store(memory(Ms)).
execute(+) -->
    load(index(M)),
    load(memory(Ms0)),
    { avlt_insert(M, 1, Ms0, Ms) },
    store(memory(Ms)).
execute(-) -->
    load(index(M)),
    load(memory(Ms0)),
    {   avlt_search(Ms0, M, V0),
        '$integer_add'(-1, V0, V),
        avlt_insert(M, V, Ms0, Ms)
    }, !,
    store(memory(Ms)).
execute(-) -->
    load(index(M)),
    load(memory(Ms0)),
    { avlt_insert(M, -1, Ms0, Ms) },
    store(memory(Ms)).
execute(>) -->
    load(index(M0)),
    { '$integer_add'(1, M0, M) },
    store(index(M)).
execute(<) -->
    load(index(M0)),
    { '$integer_add'(-1, M0, M) },
    store(index(M)).
execute([I|Is]) -->
    load(index(M)),
    load(memory(Ms)),
    { avlt_search(Ms, M, V), V @\= 0 }, !,
    map(execute, [I|Is]),
    execute([I|Is]).
execute([_|_]) --> [].
execute([]) -->
    load(index(M)),
    load(memory(Ms)),
    { avlt_search(Ms, M, V), V @\= 0 }, !,
    execute([]).
execute([]) --> [].
execute(.) -->
    load(index(M)),
    load(memory(Ms)),
    {   avlt_search(Ms, M, V),
        char_code(C, V),
        stream_property(So, alias(user_output)),
        '$stream_put'(char, So, C),
        '$stream_flush'(So)
    }.
execute(',') -->
    load(index(M)),
    load(memory(Ms0)),
    {   stream_property(Si, alias(user_input)),
        '$stream_get'(char, Si, C),
        char_code(C, V),
        avlt_insert(M, V, Ms0, Ms)
    },
    store(memory(Ms0)).

interpreter(Is) --> machine, map(execute, Is).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Parser
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

parser(Cs0, _Is) :-
    \+ ground(Cs0), !,
    throw(error(instantiation_error,parser/2)).
parser(Cs0, Is) :-
    phrase(map(clean, Cs0), Cs),
    phrase(map(instruction, Is), Cs), !.

clean(C) --> { list_map(@\=(C), "+-<>.,[]") }, !.
clean(C) --> [C].

instruction(I) --> [I], { list_element("+-<>.,", I) }.
instruction(I) --> "[", map(instruction, I), "]".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").

interpreter(q) :-
    Cs = "+[>+<-]",
    % Cs = "+[]",
    interpret(Cs).

interpreter(hello) :-
    % Hello World!
    Cs = "++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.",
    interpret(Cs).
interpreter(mandelbrot) :-
    phrase_from_file(map(identity, Cs), [type(text)], "mandelbrot.bf"), !,
    interpret(Cs).

interpret(Cs) :-
    parser(Cs, Is),
    phrase(interpreter(Is), [S0|_], [S]),
    nl,
    portray_clause(user_output, [S0,S]).

compile(Cs0) :-
    parser(Cs0, Is),
    phrase(emit(Is), Cs),
    stream_property(So, alias(user_output)),
    list_map('$stream_put'(char, So), Cs),
    '$stream_flush'(So).

compile(hello) :-
    % Hello World!
    Cs = "++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.",
    compile(Cs).
compile(mandelbrot) :-
    phrase_from_file(map(identity, Cs), [type(text)], "mandelbrot.bf"), !,
    compile(Cs).

% ordines -t halt bf0 -g 'compile(hello)' > tmp.S
% nasm -g -F dwarf -f elf64 -o tmp.o tmp.S && ld.lld -o tmp tmp.o
% ./tmp
