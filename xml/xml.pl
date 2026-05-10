:- library("dcg").


identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


attribute(K-V) --> " ", map(identity, K), "=""", map(identity, V), """".

element(tag(Name,Attributes)) -->
    "<", map(identity, Name), map(attribute, Attributes), " />".
element(tag(Name,Attributes,Elements)) -->
    "<", map(identity, Name), map(attribute, Attributes), ">",
    map(element, Elements),
    "</", map(identity, Name), ">".
element(content(Cs)) -->
    map(identity, Cs).
