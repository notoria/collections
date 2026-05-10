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

0b0000 % empty.
% white.
0b0001 % king.
0b0010 % queen.
0b0011 % rook.
0b0100 % bishop.
0b0101 % knight.
0b0111 % pawn.
% black.
0b1001 % king.
0b1010 % queen.
0b1011 % rook.
0b1100 % bishop.
0b1101 % knight.
0b1111 % pawn.

0b1000 % invalid.

% 4 * 64 = 256

% _ = pos(X, Y).
