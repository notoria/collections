:- library("dcg").


identity(X) --> [X].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

instruction(copy(R0,R1)) -->
    { atom_chars(R0, Cs0), atom_chars(R1, Cs1) },
    "mov ", map(identity, Cs0), ", ", map(identity, Cs1).
instruction(add(R0,R1)) -->
    { atom_chars(R0, Cs0), atom_chars(R1, Cs1) },
    "add ", map(identity, Cs0), ", ", map(identity, Cs1).
