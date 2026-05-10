:- include("bb_zero").

% 1RB0RD_1LC---_1RA1LD_1RE0LC_0LC1RC

s --> zero, read(E), a(E).

a(0) --> write(1), right, read(E), b(E).
a(1) --> write(0), right, read(E), d(E).

b(0) --> write(1), left, read(E), c(E).
b(1) --> [].

c(0) --> write(1), right, read(E), a(E).
c(1) --> write(1), left, read(E), d(E).

d(0) --> write(1), right, read(E), e(E).
d(1) --> write(0), left, read(E), c(E).

e(0) --> write(0), left, read(E), c(E).
e(1) --> write(1), right, read(E), c(E).


test :-
    phrase(s, [S0], [S]),
    portray_clause(user_output, S0-S),
    false.
