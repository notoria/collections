:- library("dcg").

flattened(T) --> { term_functor(T, _), T \= [], T \= [_|_] }, !, [T].
flattened([]) --> [].
flattened([E|Es]) --> flattened(E), flattened(Es).
