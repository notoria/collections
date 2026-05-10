reverse([], As, As).
reverse([A|As0], As1, As) :-
    reverse(As0, [A|As1], As).

dragon(Ds) :-
    % dragon("r", Ds).
    dragon(As, As, Ds).

dragon(Ds, Ds).
dragon(Ds0, Ds) :-
    maplist(inverse, Ds0, Ds1),
    reverse(Ds1, Ds2),
    append(Ds0, [r|Ds2], Ds3),
    dragon(Ds3, Ds).

dragon(Ds, [], Ds).
dragon(Ds0, Ds1, Ds) :-
    % maplist(inverse, Ds0, Ds2),
    inverse(Ds0, Ds1, Ds2, []),
    Ds1 = [r|Ds3],
    reverse(Ds2, Ds4, Ds3),
    dragon(Ds0, Ds4, Ds).

inverse(As0, As, Bs, Bs) :-
    As0 == As, !.
inverse([A|As0], As, [B|Bs0], Bs) :-
    inverse(A, B),
    inverse(As0, As, Bs0, Bs).

inverse(r, l).
inverse(l, r).

%?- dragon(As, As, Ds), write_to_stream(user_output, [ops(true)], Ds), nl, false.
