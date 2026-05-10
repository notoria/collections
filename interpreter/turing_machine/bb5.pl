:- include("tm").


a(0) --> write(1), move(right), next(b).
a(1) --> write(1), move(left), next(c).

b(0) --> write(1), move(right), next(c).
b(1) --> write(1), move(right), next(b).

c(0) --> write(1), move(right), next(d).
c(1) --> write(0), move(left), next(e).

d(0) --> write(1), move(left), next(a).
d(1) --> write(1), move(left), next(d).

e(0) --> [].
e(1) --> write(0), move(left), next(a).


:- library("format").

test :-
    phrase(machine(a), Qs, [Q]),
    portray_clause(user_output, Qs-Q),
    false.
