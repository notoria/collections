:- use_module(library(debug)).
:- use_module(library(lists)).

p([A*A], A).
p(Rs0, N) :-
    select(R0, Rs0, Rs1),
    select(R1, Rs1, Rs),
    q(R0, R1, Rs, N).
    % (   A = C,
    %     X is B + D,
    %     p([A*X|Rs], N)
    % ;   A = D,
    %     X is B + C,
    %     p([A*X|Rs], N)
    % ;   B = C,
    %     X is A + D,
    %     p([B*X|Rs], N)
    % ;   B = D,
    %     X is A + C,
    %     p([B*X|Rs], N)
    % ).

q(A*B, A*C, Rs, N) :-
    X is B + C,
    p([A*X|Rs], N).
q(A*B, C*A, Rs, N) :-
    X is B + C,
    p([A*X|Rs], N).
q(B*A, A*C, Rs, N) :-
    X is B + C,
    p([A*X|Rs], N).
q(B*A, C*A, Rs, N) :-
    X is B + C,
    p([A*X|Rs], N).
