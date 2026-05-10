:- library("avlt").
:- library("dcg").
:- library("list").
:- library("pio").
:- flag(occurs_check, false).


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
    emit_start, "\n",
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
    "  ", "%sp = alloca i64, align 8", "\n",
    "  ", "%stack = alloca [30000 x i8], align 1", "\n",
    "  ", "store i64 0, ptr %sp, align 8", "\n",
    "  ", "call void @llvm.memset.p0.i64(ptr align 1 %stack, i8 0, i64 30000, i1 false)", "\n",
    foldl(emit, Is, s(0,0), s(R0,_)),
    { list_chain(succ, [R0,R1,R2,R,_]) },
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 ", register(R0), "\n",
    "  ", register(R2), " = load i8, ptr ", register(R1), ", align 1", "\n",
    "  ", register(R), " = zext i8 ", register(R2), " to i64", "\n",
    "  ", "ret i64 ", register(R), "\n",
    "}", "\n".


register(R) --> { number_chars(R, Cs) }, "%", map(emit_any, Cs).

label(L) --> { number_chars(L, Cs) }, "bb", map(emit_any, Cs).

% emit(I, S0, S) -->
%     { portray_clause(user_error, [I,S0,S]), false }.
emit('+', s(R0,L), s(R,L)) -->
    { list_chain(succ, [R0,R1,R2,R3,R]) },
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 ", register(R0), "\n",
    "  ", register(R2), " = load i8, ptr ", register(R1), ", align 1", "\n",
    "  ", register(R3), " = add i8 ", register(R2), ", 1", "\n",
    "  ", "store i8 ", register(R3), ", ptr ", register(R1), ", align 1", "\n".
emit('-', s(R0,L), s(R,L)) -->
    { list_chain(succ, [R0,R1,R2,R3,R]) },
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 ", register(R0), "\n",
    "  ", register(R2), " = load i8, ptr ", register(R1), ", align 1", "\n",
    "  ", register(R3), " = sub i8 ", register(R2), ", 1", "\n",
    "  ", "store i8 ", register(R3), ", ptr ", register(R1), ", align 1", "\n".
emit('>', s(R0,L), s(R,L)) -->
    { list_chain(succ, [R0,R1,R]) },
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = add i64 ", register(R0), ", 1", "\n",
    "  ", "store i64 ", register(R1), ", ptr %sp, align 1", "\n".
emit('<', s(R0,L), s(R,L)) -->
    { list_chain(succ, [R0,R1,R]) },
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = sub i64 ", register(R0), ", 1", "\n",
    "  ", "store i64 ", register(R1), ", ptr %sp, align 1", "\n".
emit([I|Is], s(R0,L0), S) -->
    { list_chain(succ, [R0,R1,R2,R3,R]), list_chain(succ, [L0,L1,L2,L]) },
    "  ", "br label %", label(L1), "\n",
    label(L1), ":", "\n",
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 ", register(R0), "\n",
    "  ", register(R2), " = load i8, ptr ", register(R1), ", align 1", "\n",
    "  ", register(R3), " = icmp ne i8 ", register(R2), ", 0", "\n",
    "  ", "br i1 ", register(R3), ", label %", label(L2), ", label %", label(L), "\n",
    label(L2), ":", "\n",
    foldl(emit, [I|Is], s(R,L), S),
    "  ", "br label %", label(L1), "\n",
    label(L), ":", "\n".
emit([], s(R0,L0), s(R,L)) -->
    { list_chain(succ, [R0,R1,R2,R3,R]), list_chain(succ, [L0,L1,L]) },
    "  ", "br label %", label(L1), "\n",
    label(L1), ":", "\n",
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 ", register(R0), "\n",
    "  ", register(R2), " = load i8, ptr ", register(R1), ", align 1", "\n",
    "  ", register(R3), " = icmp ne i8 ", register(R2), ", 0", "\n",
    "  ", "br i1 ", register(R3), ", label %", label(L1), ", label %", label(L), "\n",
    label(L), ":", "\n".
emit('.', s(R0,L), s(R,L)) -->
    { list_chain(succ, [R0,R1,R2,R3,R4,R]) },
    "  ", register(R0), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R1), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 ", register(R0), "\n",
    "  ", register(R2), " = load i8, ptr ", register(R1), ", align 1", "\n",
    "  ", register(R3), " = zext i8 ", register(R2), " to i32", "\n",
    "  ", register(R4), " = call i32 @putchar(i32 ", register(R3), ")", "\n".
emit(',', s(R0,L), s(R,L)) -->
    { list_chain(succ, [R0,R1,R2,R3,R]) },
    "  ", register(R0), " = call i32 @getchar()", "\n",
    "  ", register(R1), " = trunc i32 ", register(R0), " to i8", "\n",
    "  ", register(R2), " = load i64, ptr %sp, align 8", "\n",
    "  ", register(R3), " = getelementptr inbounds [30000 x i8], ptr %stack, i64 0, i64 ", register(R2), "\n",
    "  ", "store i8 ", register(R1), ", ptr ", register(R3), ", align 1", "\n".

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
    phrase_from_file(map(emit_any, Cs), [type(text)], "mandelbrot.bf"), !,
    interpret(Cs).

interpret(Cs) :-
    parser(Cs, Is),
    phrase(interpreter(Is), [S0|_], [S]),
    nl,
    portray_clause(user_output, [S0,S]).

'@compile'(Cs0) :-
    parser(Cs0, Is),
    phrase(emit(Is), Cs),
    stream_property(So, alias(user_output)),
    list_map('$stream_put'(char, So), Cs),
    '$stream_flush'(So).

compile(hello) :-
    % Hello World!
    Cs = "++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.",
    '@compile'(Cs).
compile(mandelbrot) :-
    phrase_from_file(map(emit_any, Cs), [type(text)], "mandelbrot.bf"), !,
    '@compile'(Cs).

% GraphViz: opt --dot-cfg main.ll; dot .main.dot -Tsvg > bf.svg
% Optimization: opt -S -o optimized.ll main.ll

% ordines -t halt -l bf -g 'compiler(hello)' > tmp.ll
% clang -o tmp tmp.ll
% llc -o tmp.s tmp.ll; as -o tmp.o tmp.s; ld.lld -o tmp -dynamic-linker /lib/ld-linux-x86-64.so.2 /usr/lib/crt1.o /usr/lib/crti.o -lc tmp.o /usr/lib/crtn.o
% llc -o tmp.s tmp.ll; as -o tmp.o tmp.s; ld.lld -o tmp tmp.o /usr/lib/musl/lib/crt1.o /usr/lib/musl/lib/crti.o /usr/lib/musl/lib/crtn.o /usr/lib/musl/lib/libc.a
% ./tmp
