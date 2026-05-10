:- library("format").
:- library("list").

%?- '$op'(150, fx, #).

% Common Subexpression Elimination.
cse(Is0, Is) :-
    cse_([], Is0, Is).

cse_(_, [], []).
cse_(Ps, [R=Op0|Is0], Is) :-
    list_element(Ps, R-_), !,
    cse_(Ps, Is0, Is).
cse_(Ps0, [R=Op0|Is0], [R=Op|Is]) :-
    Op0 =.. [O|As0],
    list_map(replace(Ps0), As0, As),
    Op =.. [O|As],
    findall(R0-R, list_element(Is0, R0=Op0), Ps, Ps0),
    cse_(Ps, Is0, Is).

replace(Ps, v(A), v(B)) :-
    list_element(Ps, A-B), !.
replace(_, A, A).

constant_folding([], []).
constant_folding([I0|Is0], [I|Is]) :-
    once(fold(I0, I)),
    constant_folding(Is0, Is).

fold(A=c(B)+c(C), A=c(D)) :-
    '$integer_add'(B, C, D).
fold(A=c(B)-c(C), A=c(D)) :-
    '$integer_add'(D, C, B).
fold(A=c(B)*c(C), A=c(D)) :-
    '$integer_mul'(B, C, D).
fold(A=c(B)/c(C), A=c(D)) :-
    '$integer_mul'(D, C, B).
fold(I, I).

q :-
    Is0 = [
        a = get(0),
        b = get(1),
        r0 = v(b) + c(17),
        r1 = v(a) * v(r0),
        r2 = v(b) + c(17),
        r3 = v(r1) + v(r2)
    ],
    cse(Is0, Is),
    portray_clause(user_output, [Is0,Is]),
    false.
