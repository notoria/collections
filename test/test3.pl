% ordines

runner :-
    length(As, N0),
    map(template, As),
    term_variables(As, Vs),
    call_nth(alleq(Vs), N1),
    log(1048576, N1, [N0,N1]),
    check(As),
    log(1, 0, As),
    false.

log(N0, N, Term) :-
    '$div_rem_floor'(N, N0, _, 0),
    write_to_stream(user_output, [ops(true)], Term), nl,
    false.
log(_, _, _).

check(As) :-
    map(call, As),
    '$term_cycles'(As, Cs),
    check_(As, Cs).

check_(As, []) :-
    \+ acyclic_term(As).
check_(As, [C|Cs]) :-
    element([C|Cs], C0),
    acyclic_term(C0).


template(_=[_|_]).

alleq([]).
alleq([A|As]) :-
    split_eq(A, As, Cs),
    % split(As, Bs, Cs),
    % map(=(A), Bs),
    alleq(Cs).

split([], [], []).
split([A|As], [A|Bs], Cs) :-
    split(As, Bs, Cs).
split([A|As], Bs, [A|Cs]) :-
    split(As, Bs, Cs).

split_eq(_, [], []).
split_eq(Z, [Z|As], Bs) :-
    split_eq(Z, As, Bs).
split_eq(Z, [A|As], [A|Bs]) :-
    split_eq(Z, As, Bs).
