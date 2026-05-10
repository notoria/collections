:- library("dcg").
:- library("list").

% Source: https://llvm.org/docs/LangRef.html

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

identity(E) --> [E].

comma(_G__1, []) --> [].
comma(G__1, [E|Es]) --> call(G__1, E), '@comma'(G__1, Es).

'@comma'(_G__1, []) --> [].
'@comma'(G__1, [E|Es]) --> ", ", call(G__1, E), '@comma'(G__1, Es).


register('%'(Name)) --> "%", atom(Name).
register('@'(Name)) --> "@", atom(Name).

number(N) --> { number_chars(N, Cs) }, map(identity, Cs).
atom(A) --> { atom_chars(A, Cs) }, map(identity, Cs).

option(align(N)) -->
    ",", " ", "align", " ", number(N).
option(type(Ty,N)) -->
    ",", " ", type(Ty), " ", number(N).

type(void) --> "void".
type(ptr) --> "ptr".
type(int(N)) --> { number_chars(N, Cs) }, "i", map(identity, Cs).
% type(flt(N)) --> { number_chars(N, Cs) }, "f", map(identity, Cs).
% type(str([T|Ts])) --> "type { ", type(T), map('@type', Ts), " }".

value(Value) --> { term_to_chars(Value, [ops(true)], Cs) }, map(identity, Cs).

label(Cs) -->
    "label", " ", map(identity, Cs).

value_label0(V-L) --> " ", value(V), ",", " ", label(L).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Module
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% mod(Name,Fns)

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Functions
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% fn(Name,BBs)

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Basic Block
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% bb(ID,Is)

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Instruction reference
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/*
    Terminator Instruction
*/

% The ‘ret’ instruction is used to return control flow (and optionally a value)
% from a function back to the caller.
ret(T) -->
    "  ", "ret", " ", type(T), "\n".

% The ‘br’ instruction is used to cause control flow to transfer to a different
% basic block in the current function. There are two forms of this instruction,
% corresponding to a conditional branch and an unconditional branch.
br(Cond, IfTrue, IfFalse) -->
    "  ", "br",
    " ", "i1", " ", register(Cond), ",",
    " ", label(IfTrue), ",",
    " ", label(IfFalse)), "\n".

br(Dest) -->
    "  ", "br", " ", label(Dest), "\n".

% The ‘unreachable’ instruction has no defined semantics.
unreachable -->
    "  ", "unreachable", "\n".

/*
    Binary Operations
*/

% The ‘add’ instruction returns the sum of its two operands.
add(T, O0, O1) -->
    "  ", "add", " ", type(T), " ", value(O0), ",", " ", value(O1).

% The ‘sub’ instruction returns the sum of its two operands.
sub(T, O0, O1) -->
    "  ", "sub", " ", type(T), " ", value(O0), ",", " ", value(O1).

% The ‘mul’ instruction returns the sum of its two operands.
mul(T, O0, O1) -->
    "  ", "mul", " ", type(T), " ", value(O0), ",", " ", value(O1).

/*
    Bitwise Binary Operations
*/

% The ‘shl’ instruction returns the first operand shifted to the left a
% specified number of bits.
shl(T, O0, O1) -->
    "  ", "shl", " ", type(T), " ", value(O0), ",", " ", value(O1).

% The ‘lshr’ instruction (logical shift right) returns the first operand
% shifted to the right a specified number of bits with zero fill.
lshr(T, O0, O1) -->
    "  ", "lshr", " ", type(T), " ", value(O0), ",", " ", value(O1).

% The ‘ashr’ instruction (arithmetic shift right) returns the first operand
% shifted to the right a specified number of bits with sign extension.
ashr(T, O0, O1) -->
    "  ", "ashr", " ", type(T), " ", value(O0), ",", " ", value(O1).

% The ‘and’ instruction returns the bitwise logical and of its two operands.
and(T, O0, O1) -->
    "  ", "and", " ", type(T), " ", value(O0), ",", " ", value(O1).

% The ‘or’ instruction returns the bitwise logical inclusive or of its two
% operands.
ior(T, O0, O1) -->
    "  ", "or", " ", type(T), " ", value(O0), ",", " ", value(O1).

% The ‘xor’ instruction returns the bitwise logical exclusive or of its two
% operands. The xor is used to implement the “one’s complement” operation,
% which is the “~” operator in C.
xor(T, O0, O1) -->
    "  ", "xor", " ", type(T), " ", value(O0), ",", " ", value(O1).

/*
    Memory Access and Addressing Operations
*/

% The ‘alloca’ instruction allocates memory on the stack frame of the
% currently executing function, to be automatically released when this
% function returns to its caller.
alloca(T, N, A, S) -->
    "  ", "alloca",
        " ", type(T), ",",
        " ", type(T), " ", integer(N), ",",
        " ", align(A), ","
        " ", addrspace(S), "\n".
% alloca(Type, Options) -->
%     "  ", "alloca", " ", type(Type), map(option, Options), "\n".

% The ‘load’ instruction is used to read from memory.
load(T, P, A) -->
    "  ", "load", " ", type(T), ",",
    " ", "ptr", " ", register(P), ",",
    " ", "align", align(A), "\n".

% The ‘store’ instruction is used to write to memory.
store(T, V, P, A) -->
    "  ", "store", " ", type(T), " ", value(V), ",",
    " ", "ptr", " ", register(P), ",",
    " ", "align", align(A), "\n".

% The ‘fence’ instruction is used to introduce happens-before edges between
% operations.
fence(O) -->
    "  ", "fence", " ", ordering(O), "\n".

/*
    Conversion Operations
*/

% The ‘trunc’ instruction truncates its operand to the type ty2.
trunc(T0, V, T1) -->
    "  ", "trunc", type(T0), " ", value(V), " ", "to", " ", type(T1).

% The ‘zext’ instruction zero extends its operand to type ty2.
zext(T0, V, T1) -->
    "  ", "zext", type(T0), " ", value(V), " ", "to", " ", type(T1).

% The ‘sext’ sign extends value to the type ty2.
sext(T0, V, T1) -->
    "  ", "sext", type(T0), " ", value(V), " ", "to", " ", type(T1).

/*
    Other Operations
*/

% The ‘icmp’ instruction returns a boolean value or a vector of boolean values
% based on comparison of its two integer, integer vector, pointer, or pointer
% vector operands.
icmp(C, T, O0, O1) -->
    "  ", "icmp", " ", register(C), " ", type(T), " ", value(O0), ",",
    " ", value(O1).

% The ‘phi’ instruction is used to implement the φ node in the SSA graph
% representing the function.
phi(T, VLs) -->
    "  ", "phi", " ", type(T), map(value_label0, VLs).

% The ‘call’ instruction represents a simple function call.
call(Ty, FnPtrVal, Args) -->
    " ", "call", " ", type(Ty), register(FnPtrVal), "(", args(Args), ")", "\n".

args([]) --> [].
args([A|As]) -->
    arg(A),
    map('@arg', As).

'@arg'(A) --> ",", " ", arg(A).

arg(T-V) --> type(T), " ", value(V).


% opt --dot-cfg main.ll; dot main.dot -Tsvg
test :-
    halt.
