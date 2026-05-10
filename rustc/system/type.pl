:- library("dcg").
:- library("list").

id(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

enum(usize).

struct('Tuple1').
struct('Tuple1'(_)).
struct('Tuple2'(_,_)).

ref(&(shared,_)).
ref(&(unique,_)).

type(T) :-
    enum(T).
type(T) :-
    struct(T).

builder(D, N, T) :-
    findall(
        T0,
        (   between(0, N, I),
            '$integer_chars'(I, Cs0),
            list_append("Ty", Cs0, Cs),
            atom_chars(A, Cs),
            term_functor(T0, A/I)
        ),
        Ts
    ),
    list_length(Ls, D),
    list_foldl(build(Ts), Ls, _, T).

build(Ts, _, T0, T) :-
    copy(T0, T),
    term_variables(T, Vs),
    list_map(choose(Ts), Vs).

choose(Ts, T) :-
    list_element(Ts, T0),
    copy(T0, T).

type(N) -->
    "type ", name("Ty", N),
    "<", generic("T", 0, N), ">",
    " = ",
    "(", generic("T", 0, N), ")",
    ";\n".

name(Cs0, N) -->
    { '$integer_chars'(N, Cs1) },
    map(id, Cs0),
    map(id, Cs1).

generic(Cs0, N0, N) -->
    { N0 @< N, '$integer_add'(1, N0, N1) }, !,
    name(Cs0, N0), ", ",
    generic(Cs0, N1, N).
generic(Cs0, N, N) --> [].

decl_ref --> "struct Ref<'_0, T>(&'_0 T);\n".

desc_ref(L, T) -->
    { '$integer_chars'(L, Cs)},
    "Ref", "<", map(id, ['''','_'|Cs]), ", ", desc_ty(T), ">".

desc_ty(ref(L, T)) --> desc_ref(L, T).
desc_ty(tuple(Ts)) --> desc_tuple(Ts).

% type(struct(Ls,Ts)) -->
%     "struct St",
%     "<", lt(Ls), ">",
%     "(", '@ty'(Ts), ")",
%     ";\n".

