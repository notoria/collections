number(X) :-
    nonvar(X),
    (integer(X) ; float(X) ; rational(X)).

simplify(Expr0, Expr) :-
    simplify_eq_(Expr0, Expr).

% Addition.
simplify_(X + Y, Z) :- number(X), number(Y), Z is X + Y.
simplify_(X + Y + R1, Z + R1) :- number(X), number(Y), Z is X + Y.
simplify_(R0 + X + Y + R1, R0 + Z + R1) :- number(X), number(Y), Z is X + Y.
simplify_(R0 + X + Y, R0 + Z) :- number(X), number(Y), Z is X + Y.
% Addition's commutativity.
simplify_(X + Y + R1, Y + X + R1) :- atom(X), number(Y).
simplify_(R0 + X + Y, R0 + Y + X) :- atom(X), number(Y).
simplify_(R0 + X + Y + R1, R0 + Y + X + R1) :- atom(X), number(Y).
% Multiplication's commutativity.
simplify_(X * Y + R1, Y * X + R1) :- atom(X), number(Y).
simplify_(R0 + X * Y, R0 + Y * X) :- atom(X), number(Y).
simplify_(R0 + X * Y + R1, R0 + Y * X + R1) :- atom(X), number(Y).
% Multiplication.
simplify_(X * Y, Z) :- number(X), number(Y), Z is X * Y.
simplify_(X * Y + R1, Z + R1) :- number(X), number(Y), Z is X * Y.
simplify_(R0 + X * Y + R1, R0 + Z + R1) :- number(X), number(Y), Z is X * Y.
simplify_(R0 + X * Y, R0 + Z) :- number(X), number(Y), Z is X * Y.

simplify_eq_(E0, E) :-
    simplify_(E0, E1),
    simplify_eq_(E1, E).
simplify_eq_(E, E).
