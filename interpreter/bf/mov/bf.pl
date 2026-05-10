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

emit_start --> "\
section .text\n\
    global _start\n\
\n\
_start:\n\
    call main\n\
\n\
    mov rdi, rax\n\
    mov rax, 0x3c\n\
    syscall\n\
".


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").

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

get_chars(Si, Cs0) :-
    '$stream_get'(char, Si, C), !,
    [C|Cs] = Cs0,
    get_chars(Si, Cs).
get_chars(_Si, []).

compiler :-
    stream_property(Si, alias(user_iput)),
    stream_property(So, alias(user_output)),
    % '$stream_get'(chars(_), Si, Cs),
    % '$stream_gets'(char(_), Si, Cs, []),
    get_chars(Si, Cs),
    compile(Cs).

% ordines -t halt -l bf -g 'compile(hello)' > tmp.S
% nasm -g -F dwarf -f elf64 -o tmp.o tmp.S && ld.lld -o tmp tmp.o
% ./tmp
