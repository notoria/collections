play :-
    loop(25, a).

loop(_, =) :- halt.
loop(N, _) :-
    read(Input),
    compare(Order, Input, N),
    write(Order), nl,
    loop(N, Order).
