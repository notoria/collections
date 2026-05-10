:- library("dcg").
:- library("list").

% https://us.metamath.org/other.html#verifiers


database(OSSs) --> map(outermost_scope_stmt, OSSs).

outermost_scope_stmt(S) --> include_stmt(S).
outermost_scope_stmt(S) --> constant_stmt(S).
outermost_scope_stmt(S) --> stmt(S).

include_stmt(include(F)) --> "$[", filename(F), "$]".

constant_stmt(constants([C|Cs])) --> "$c", map(constant, [C|Cs]), "$.".

stmt(S) --> block(S).
stmt(S) --> variable_stmt(S).
stmt(S) --> disjoint_stmt(S).
stmt(S) --> hypothesis_stmt(S).
stmt(S) --> assert_stmt(S).

block(block(Cs)) --> "${", map(stmt, Cs), "$}".

variable_stmt(variables([V|Vs])) --> "$v", map(variable, [V|Vs]), "$.".

disjoint_stmt(disjoint([V0,V|Vs])) --> "$d", map(variable, [V0,V|Vs]), "$.".

hypothesis_stmt(S) --> floating_stmt(S).
hypothesis_stmt(S) --> essential_stmt(S).

floating_stmt(floating(L,T,V)) -->
    label(L), "$f", typecode(T), variable(V), "$.".

essential_stmt(essential(L,T,Ms)) -->
    label(L), "$e", typecode(T), map(math_symbol, Ms), "$.".

assert_stmt(S) --> axiom_stmt(S).
assert_stmt(S) --> provable_stmt(S).

axiom_stmt(axiom(L,T,Ms)) -->
    label(L), "$a", typecode(T), map(math_symbol, Ms), "$.".

provable_stmt(provable(L,T,Ms,P)) -->
    label(L), "$p", typecode(T), map(math_symbol, Ms), "$=", proof(P), "$.".

proof(P) --> uncompressed_proof(P).
proof(P) --> compressed_proof(P).

uncompressed_proof(unc_p(Ls)) -->
    map(label, [L|Ls]).
compressed_proof(c_p(Ls,[B|Bs])) -->
    "(", map(label, Ls), ")", map(compressed_proof_block, [B|Bs]).

typecode(tc(C)) --> constant(C).

filename(file(Cs)). --> math_symbol(Cs).
constant(c(Cs)). --> math_symbol(Cs).
variable(v(Cs)). --> math_symbol(Cs).

printable_sequence([C|Cs]) -->
    map(printable_character_, [C|Cs]),
    { list_map(@\=('$'), [C|Cs]) }.

math_symbol([C|Cs]) --> map(printable_character_, [C|Cs]).

printable_character_(C) -->
    [C],
    { char_code(C, Code), integer_between(0x21, 0x7e, Code) }.

label(C) --> letter_or_digit_(C).
label('.') --> ".".
label('-') --> "-".
label('_') --> "_".

letter_or_digit_(C) -->
    [C],
    {   list_element(
            "ABCDEFGHIJKLMNOPQRSTUVWXZabcdefghijklmnopqrstuvwxz0123456789", C
        )
    }.

compressed_proof_block([C|Cs]) -->
    map(identity, [C|Cs]),
    { list_map(list_element("ABCDEFGHIJKLMNOPQRSTUVWXZ?"), [C|Cs]) }.

whitespace --> comment.
whitespace --> map(whitespace_, [_|_]).

comment --> "$(", map(identity, _), "$)".

whitespace_(' ') --> " ".
whitespace_('\t') --> "\t".
whitespace_('\r') --> "\r".
whitespace_('\n') --> "\n".
whitespace_('\f') --> "\f".


map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

identity(E) --> [E].
