:- use_module(library(dcgs)).

seq([]) --> [].
seq([E|Es]) --> [E], seq(Es).

attributes([]) --> [].
attributes([K-V|KVs]) --> " ", seq(K), "=""", seq(V), """", attributes(KVs).

node(Node, Attributes, Es) -->
    "<", seq(Node), attributes(Attributes), ">",
    elements(Es),
    "</", seq(Node), ">".

tag(Tag, Attributes) --> "<", seq(Tag), attributes(Attributes), " />".

elements([]) --> [].
elements([E|Es]) --> element(E), elements(Es).

element(node(N, A, D)) --> node(N, A, D).
element(tag(T, A)) --> tag(T, A).
element(text(Cs)) --> seq(Cs).
