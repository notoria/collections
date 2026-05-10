boolean(0).
boolean(1).

not(0, 1).
not(1, 0).

nand(0, B, 1) :-
    boolean(B).
nand(1, B0, B) :-
    not(B0, B).

% nand2tetris:
% not(B0, B) :- nand(1, B0, B).
% and(B0, B1, B) :- nand(B0, B1, B2), nand(1, B2, B).

and(0, B, 0) :-
    boolean(B).
and(1, B, B) :-
    boolean(B).

ior(0, B, B) :-
    boolean(B).
ior(1, B, 1) :-
    boolean(B).

xor(B0, B1, B) :-
    B0 == B1, !,
    B = 0.
xor(B0, B1, B) :-
    boolean(B0),
    boolean(B1),
    '@xor'(B0, B1, B).
    % if_(B0 = B1, B = 0, B = 1).

'@xor'(B0, B0, B) :-
    !,
    B = 0.
'@xor'(_, _, 1).

eqv(B0, B1, B) :-
    B0 == B1, !,
    B = 1.
eqv(B0, B1, B) :-
    boolean(B0),
    boolean(B1),
    '@eqv'(B0, B1, B).
    % if_(B0 = B1, B = 1, B = 0).

'@eqv'(B0, B0, B) :-
    !,
    B = 1.
'@xor'(_, _, 0).
