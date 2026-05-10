nat(0).
nat(s(S)) :-
    nat(S).

% Correct.
% equal(0, 0).
% equal(s(A), s(B)) :-
%     equal(A, B).
% Correct.
% equal(S, S) :- nat(S).

% Complete.
equal(S, S).

% Complete.
less(0, s(_)).
less(s(A), s(B)) :-
    less(A, B).

% Complete.
greater(A, B) :-
    less(B, A).

% cmp(<,    0, s(_)).
% cmp(=,    0,    0).
% cmp(>, s(_),    0).
% cmp(R, s(A), s(B)) :-
%     cmp(R, A, B).

% Complete.
cmp(R, 0, B) :-
    zero_cmp(R, B).
cmp(R, s(A), B) :-
    nonzero_cmp(R, A, B).

zero_cmp(R, 0) :-
    R = (=).
zero_cmp(R, s(_)) :-
    R = (<).

nonzero_cmp(>, _, 0).
nonzero_cmp(R, A, s(B)) :-
    cmp(R, A, B).

