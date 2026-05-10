/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Arithmetic.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

abs(S0, S) :-
    '$integer_abs'(S0, S).

add(N, S0, S) :-
    '$integer_add'(N, S0, S).

sub(N, S0, S) :-
    '$integer_add'(N, S, S0).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Chess.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% board(White, Black, Who).
% White = bb(Pieces, Castles).
% Black = bb(Pieces, Castles).
% Castles = [left, right].
% Pieces = [k-BB, q-BB, r-BB, b-BB, n-BB, p-BB].

% 0 1 2 3 4 5 6 7

% 0 0 0 0 0 0 0 0   0
% 0 0 0 0 0 0 0 0   1
% 0 0 0 0 0 0 0 0   2
% 0 0 0 0 0 0 0 0   3
% 0 0 0 0 0 0 0 0   4
% 0 0 0 0 0 0 0 0   5
% 0 0 0 0 0 0 0 0   6
% 0 0 0 0 0 0 0 0   7

% 0b0000 % empty.
% % white.
% 0b0001 % king.
% 0b0010 % queen.
% 0b0011 % rook.
% 0b0100 % bishop.
% 0b0101 % knight.
% 0b0111 % pawn.
% % black.
% 0b1001 % king.
% 0b1010 % queen.
% 0b1011 % rook.
% 0b1100 % bishop.
% 0b1101 % knight.
% 0b1111 % pawn.

%%0b1000 % invalid.

% 4 * 64 = 256

% _ = pos(X, Y).

color(white).
color(black).

%piece(white,king,position(X,Y),[]).

move(king, position(X0,Y0), position(X,Y)) :-
    N = 1,
    element([
        sub(N)-sub(N),sub(N)-(=),sub(N)-add(N),
        (=)-sub(N),              (=)-add(N),
        add(N)-sub(N),add(N)-(=),add(N)-add(N)
    ], G0_0-G1_0),
    call(G0_0, X0, X),
    call(G1_0, Y0, Y),
    all(between(0,7), [X,Y]).
    % element([succ(X0,X),X0=X,succ(X,X0)], G0_0),
    % element([succ(Y0,Y),Y0=Y,succ(Y,Y0)], G1_0),
    % all(call, [G0_0,G1_0]),
    % all(between(0,7), [X,Y]),
    % foldl(call, [sub(X0),abs], X, S0),
    % foldl(call, [sub(Y0),abs], Y, S1),
    % add(S0, S1, S),
    % S @> 0, S @=< 2.
move(queen, position(X0,Y0), position(X,Y)) :-
    between(1, 7, N),
    element([add(N),sub(N)], G0_0),
    element([add(N),sub(N)], G1_0),
    call(G0_0, X0, X),
    call(G1_0, Y0, Y),
    all(between(0,7), [X,Y]).
move(queen, position(X0,Y0), position(X,Y)) :-
    between(1, 7, N),
    element([add(N),sub(N)], G_0),
    element([(X0-X)+(Y0-Y),(Y0-Y)+(X0-X)], (Z0-Z)+(A-A)),
    call(G_0, Z0, Z),
    all(between(0,7), [X,Y]).
move(bishop, position(X0,Y0), position(X,Y)) :-
    between(1, 7, N),
    element([add(N),sub(N)], G0_0),
    element([add(N),sub(N)], G1_0),
    call(G0_0, X0, X),
    call(G1_0, Y0, Y),
    all(between(0,7), [X,Y]).
move(rook, position(X0,Y0), position(X,Y)) :-
    between(1, 7, N),
    element([add(N),sub(N)], G_0),
    element([(X0-X)+(Y0-Y),(Y0-Y)+(X0-X)], (Z0-Z)+(A-A)),
    call(G_0, Z0, Z),
    all(between(0,7), [X,Y]).
move(knight, position(X0,Y0), position(X,Y)) :-
    element([2-1,1-2], N0-N1),
    element([add(N0),sub(N0)], G0_0),
    element([add(N1),sub(N1)], G1_0),
    call(G0_0, X0, X),
    call(G1_0, Y0, Y),
    all(between(0,7), [X,Y]).
