:- library("avlt").
:- library("dcg").
:- library("list").
:- library("pio").

% TODO: Debug this.
% $ ordines -t halt bfk -g 'compile("+[]")' > /tmp/main.ll
% $ clang -o /tmp/main /tmp/main.ll
% $ /tmp/main # It doesn't loop.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compiler
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

emit(Is) -->
    emit_start,
    "\n",
    emit_main(Is).

emit_start --> "\
target triple = ""x86_64-pc-linux-gnu""\n\
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg)\n\
declare i32 @putchar(...)\n\
declare i32 @getchar(...)\n\
".

emit_main(Is) -->
    "define i64 @main() {", "\n",
    "bb0:", "\n",
    "    ", "%stack = alloca [30000 x i8], align 1", "\n",
    "    ", "call void @llvm.memset.p0.i64(ptr align 1 %stack, i8 0, i64 30000, i1 false)", "\n",
    "    ", "%i0 = add i64 0, 0", "\n",
    foldl(emit, Is, s(0,0), s(I,_)),
    { number_chars(I, Cs) },
    "    ", "%r0 = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 %i", map(emit_any, Cs), "\n",
    "    ", "%r1 = load i8, ptr %r0, align 1", "\n",
    "    ", "%r = zext i8 %r1 to i64", "\n",
    "    ", "ret i64 %r", "\n",
    "}", "\n".


% emit(I, S0, S) -->
%     { writeq([I,S0,S]), nl, false }.
emit(+, s(I0,L), s(I,L)) -->
    { succ(I0, I), list_map(number_chars, [I0,I], [Cs0,Cs]) },
    "    ", "%p", map(emit_any, Cs0), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 %i", map(emit_any, Cs0), "\n",
    "    ", "%v", map(emit_any, Cs0), ".0 = load i8, ptr %p", map(emit_any, Cs0), ", align 1", "\n",
    "    ", "%v", map(emit_any, Cs0), ".1 = add i8 %v", map(emit_any, Cs0), ".0, 1", "\n",
    "    ", "store i8 %v", map(emit_any, Cs0), ".1, ptr %p", map(emit_any, Cs0), ", align 1", "\n",
    "    ", "%i", map(emit_any, Cs), " = add i64 %i", map(emit_any, Cs0), ", 1", "\n".
emit(-, s(I0,L), s(I,L)) -->
    { succ(I0, I), list_map(number_chars, [I0,I], [Cs0,Cs]) },
    "    ", "%p", map(emit_any, Cs0), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 %i", map(emit_any, Cs0), "\n",
    "    ", "%v", map(emit_any, Cs0), ".0 = load i8, ptr %p", map(emit_any, Cs0), ", align 1", "\n",
    "    ", "%v", map(emit_any, Cs0), ".1 = sub i8 %v", map(emit_any, Cs0), ".0, 1", "\n",
    "    ", "store i8 %v", map(emit_any, Cs0), ".1, ptr %p", map(emit_any, Cs0), ", align 1", "\n",
    "    ", "%i", map(emit_any, Cs), " = add i64 %i", map(emit_any, Cs0), ", 1", "\n".
emit(>, s(I0,L), s(I,L)) -->
    { succ(I0, I), list_map(number_chars, [I0,I], [Cs0,Cs]) },
    "    ", "%i", map(emit_any, Cs), " = add i64 %i", map(emit_any, Cs0), ", 1", "\n".
emit(<, s(I0,L), s(I,L)) -->
    { succ(I0, I), list_map(number_chars, [I0,I], [Cs0,Cs]) },
    "    ", "%i", map(emit_any, Cs), " = sub i64 %i", map(emit_any, Cs0), ", 1", "\n".
% emit([I|Is], S0, S) -->
%     { number_chars(S0, Cs), succ(S0, S1) },
%     ".B", map(emit_any, Cs), ":", "\n",
%     "    ", "cmp", " byte [rsp]", ", 0x0", "\n",
%     "    ", "jz", " .E", map(emit_any, Cs), "\n",
%     foldl(emit, [I|Is], S1, S),
%     "    ", "jmp", " ", ".B", map(emit_any, Cs), "\n",
%     ".E", map(emit_any, Cs), ":", "\n".
emit([], s(I0,L0), s(I,L)) -->
    { succ(I0, I), list_chain(succ, [L0,L1,L2,L]), list_map(number_chars, [I0,I,L0,L1,L2], [Cs0,Cs,BB0,BB1,BB]) },
    "    ", "br label %bb", map(emit_any, BB1), "\n",
    "bb", map(emit_any, BB1), ":", "\n",
    "    ", "%i", map(emit_any, Cs0), ".0 = phi i64 [ %i", map(emit_any, Cs0), ", %bb", map(emit_any, BB0), " ], [ %i", map(emit_any, Cs), ", %bb", map(emit_any, BB1), " ]","\n",
    "    ", "%p", map(emit_any, Cs0), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 %i", map(emit_any, Cs0), ".0", "\n",
    "    ", "%v", map(emit_any, Cs0), " = load i8, ptr %p", map(emit_any, Cs0), ", align 1", "\n",
    "    ", "%i", map(emit_any, Cs), " = add i64 %i", map(emit_any, Cs0), ".0, 0", "\n",
    "    ", "%c", map(emit_any, Cs0), " = icmp ne i8 %v", map(emit_any, Cs0), ", 0", "\n",
    "    ", "br i1 %c", map(emit_any, Cs0), ", label %bb", map(emit_any, BB1), ", label %bb", map(emit_any, BB), "\n",
    "bb", map(emit_any, BB), ":", "\n".
emit(I, _, _) -->
    { throw(error(unimplemented_error(I),emit//3)) }.
emit(., S, S) -->
    "    ", "mov", " rax", ", 0x1", "\n", % sys_write
    "    ", "mov", " rdi", ", 0x1", "\n", % stdout
    "    ", "mov", " rsi", ", rsp", "\n", % address
    "    ", "mov", " rdx", ", 0x1", "\n", % len
    "    ", "syscall", "\n".
emit(',', S, S) -->
    "    ", "mov", " rax", ", 0x0", "\n", % sys_read
    "    ", "mov", " rdi", ", 0x0", "\n", % stdin
    "    ", "mov", " rsi", ", rsp", "\n", % address
    "    ", "mov", " rdx", ", 0x1", "\n", % len
    "    ", "syscall", "\n".

emit_any(E) --> [E].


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
        '$stream_put'(char, stream(1), C),
        '$stream_flush'(stream(1))
    }.
execute(',') -->
    load(index(M)),
    load(memory(Ms0)),
    {   '$stream_get'(char, stream(0), C),
        char_code(C, V),
        avlt_insert(M, V, Ms0, Ms)
    },
    store(memory(Ms)).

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
    phrase_from_file(map(bf_any, Cs), [type(text)], "mandelbrot.bf"), !,
    interpret(Cs).

interpret(Cs) :-
    parser(Cs, Is),
    phrase(interpreter(Is), [S0|_], [S]),
    nl,
    portray_clause(user_output, [S0,S]).

compiler(hello) :-
    % Hello World!
    Cs = "++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.",
    compile(Cs).
compiler(mandelbrot) :-
    phrase_from_file(map(bf_any, Cs), [type(text)], "mandelbrot.bf"), !,
    compile(Cs).

compile(Cs0) :-
    parser(Cs0, Is),
    phrase(emit(Is), Cs),
    list_map('$stream_put'(char, stream(1)), Cs).

% GraphViz: opt --dot-cfg main.ll; dot .main.dot -Tsvg > bf.svg
% Optimization: opt -S -o optimized.ll main.ll

% ordines -t halt -l bf0 -g 'compiler(hello)' > tmp.ll
% clang -o tmp tmp.ll
% llc -o tmp.s tmp.ll; as -o tmp.o tmp.s; ld.lld -o tmp -dynamic-linker /lib/ld-linux-x86-64.so.2 /usr/lib/crt1.o /usr/lib/crti.o -lc tmp.o /usr/lib/crtn.o
% ./tmp
