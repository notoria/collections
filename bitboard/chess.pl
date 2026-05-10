:- use_module(library(debug)).
:- use_module(library(dcgs)).

init_position(B) :-
    false.

piece(king).
piece(queen).
piece(rook).
piece(bishop).
piece(knight).
piece(pawn).

% BitBoard = bb(Piece, Position).
% Board = bitboards([BitBoard|_]).
board(bb(black, 
