:- use_module(inferences).
:- use_module(library(iso_ext)).
:- use_module(library(time)).
:- use_module(library(format)).

choice(1).
choice(2). choice(2).
choice(4) :- choice(2). choice(4) :- choice(2).
choice(8) :- choice(4). choice(8) :- choice(4).

two. two.
four. four. four. four.

test :- true.
test :- false.

goal(C) :-
    choice(C),
    false.

count_inferences(G_0, _) :-
    '$inference_count'(I0),
    '$store_global_var'(inferences, I0),
    call(G_0),
    '$fail'.
count_inferences(_, C) :-
    '$inference_count'(I),
    '$fetch_global_var'(inferences, I0),
    C is I-I0-1.
