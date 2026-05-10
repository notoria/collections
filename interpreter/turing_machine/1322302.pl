:- include("tm").


% Machine #1,322,302
% Status: Undecided
% Machine code:
%       0   1
% A     1RB ---
% B     0LC 1RD
% C     1LD 0RB
% D     0LE 0RD
% E     1LA 1LE
% Compact: 1RB---_0LC1RD_1LD0RB_0LE0RD_1LA1LE
% Database id: 1322302
q0(0) --> write(1), move(right), next(q1).
q0(1) --> [].

q1(0) --> write(0), move(left), next(q2).
q1(1) --> write(1), move(right), next(q3).

q2(0) --> write(1), move(left), next(q3).
q2(1) --> write(0), move(right), next(q1).

q3(0) --> write(0), move(left), next(q4).
q3(1) --> write(0), move(right), next(q3).

q4(0) --> write(1), move(left), next(q0).
q4(1) --> write(1), move(left), next(q4).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    Qs = [Q0|_],
    phrase(machine(q0), Qs, [Q]),
    portray_clause(user_output, Q0-Q),
    false.
