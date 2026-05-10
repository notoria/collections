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

nor(0, B0, B) :-
    not(B0, B).
nor(1, B, 0) :-
    boolean(B).

and(0, B, 0) :-
    boolean(B).
and(1, B, B) :-
    boolean(B).

or(0, B, B) :-
    boolean(B).
or(1, B, 1) :-
    boolean(B).

xor(B0, B1, B) :-
    boolean(B0),
    boolean(B1),
    '@xor'(B0, B1, B).
    % if_(B0 = B1, B = 0, B = 1).

'@xor'(B0, B0, B) :-
    !,
    B = 0.
'@xor'(_, _, 1).

:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 400, fy, ~).
:- op( 100,  fx, #).

truth_value(I, #A, V) :-
    term_arg0(A, I, V).
truth_value(I, ~F, V) :-
    truth_value(I, F, FV),
    not(FV, V).
truth_value(I, F/\G, V) :-
    truth_value(I, F, FV),
    truth_value(I, G, GV),
    and(FV, GV, V).
truth_value(I, F\/G, V) :-
    truth_value(I, F, FV),
    truth_value(I, G, GV),
    or(FV, GV, V).
