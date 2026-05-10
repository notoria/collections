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
