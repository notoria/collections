:- library("dcg").
:- library("list").

:- op(950, fx, *). *(_). goal_expansion(*_, true).

% integer

integer_and(BB0, BB1, BB) :-
    '$integer_and'(BB0, BB1, BB).

integer_ior(BB0, BB1, BB) :-
    '$integer_ior'(BB0, BB1, BB).

integer_xor(BB0, BB1, BB) :-
    '$integer_xor'(BB0, BB1, BB).

integer_shl(BB0, BB1, BB) :-
    '$integer_shl'(BB0, BB1, BB).

integer_shr(BB0, BB1, BB) :-
    '$integer_shr'(BB0, BB1, BB).

integer_ct1(BB0, BB1, BB) :-
    '$integer_ct1'(BB0, BB1, BB).

% FEN

fen(board(Ranks,Side,Castles,EP,Clock,Counter)) -->
         map(identity, F0), { dif(F0, []) },
    " ", map(identity, F1), { dif(F1, []) },
    " ", map(identity, F2), { dif(F2, []) },
    " ", map(identity, F3), { dif(F3, []) }, % En passant
    " ", map(identity, F4), { dif(F4, []) }, % 
    " ", map(identity, F5), { dif(F5, []) },
    { phrase(f0(Ranks), F0) },
    { f1(F1, Side) },
    { f2(F2, Castles) },
    { f3(F3, EP) },
    { number_chars(Clock, F4) },
    { number_chars(Counter, F5) }.

f0([R0,R1,R2,R3,R4,R5,R6,R7]) -->
         map(identity, R0), { dif(R0, []) },
    "/", map(identity, R1), { dif(R1, []) },
    "/", map(identity, R2), { dif(R2, []) },
    "/", map(identity, R3), { dif(R3, []) },
    "/", map(identity, R4), { dif(R4, []) },
    "/", map(identity, R5), { dif(R5, []) },
    "/", map(identity, R6), { dif(R6, []) },
    "/", map(identity, R7), { dif(R7, []) }.

f1("w", white).
f1("b", black).

f2("-", []).
f2(Cs0, Cs) :-
    '$sort'(@<, Cs0, Cs),
    list_equisized(Cs0, Cs),
    list_map(list_element("KQkq"), Cs).

f3("-", []).

fen_empty("8/8/8/8/8/8/8/8 w - - 0 1").
fen_start("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1").

% Pieces: King, Queen, Rook, Bishop, Knight, Pawn

% state:
% - 12 bitboards for pieces
% - side, enpassant, castle

% pieces(King,Queen,Rook,Bishop,Knight,Pawn)
% board(W,B,Side,Castles,EP,Clock,Counter)

bare(0x0000000000000000).
full(0xffffffffffffffff).

bitboard(BB) :-
    '$integer'(BB),
    full(Full),
    \+ integer_and(Full, BB, BB),
    throw(error(type_error(bitboard,BB),bitboard/1)).
bitboard(_).

pos(N, BB0, BB) :-
    between(0, 63, N),
    integer_shl(N, 1, BB1),
    integer_ior(BB0, BB1, BB).

not(BB0, BB) :-
    % full(Full), integer_xor(Full, BB0, BB).
    integer_xor(0xffffffffffffffff, BB0, BB).

'@rank'(0xff).

rank(N0, BB) :-
    '@rank'(Rank),
    between(0, 7, N0),
    integer_shl(3, N0, N),
    integer_shl(N, Rank, BB).

'@file'(0x0101010101010101).

file(N, BB) :-
    '@file'(File),
    between(0, 7, N),
    integer_shl(N, File, BB).

diag(_BB) :-
    false.

sqr(N, BB) :-
    between(0, 63, N),
    integer_shl(N, 1, BB).

move(Board0, Board) :-
    term_arg0(2, Board0, Side),
    move(Side, Board0, Board).

move(
    white,
    board(W0,B0,white,Castles0,EP0,Clock0,Counter),
    board( W, B,black, Castles, EP, Clock,Counter)
) :-
    false.
move(
    black,
    board(W0,B0,black,Castles0,EP0,Clock0,Counter0),
    board( W, B,white, Castles, EP, Clock, Counter)
) :-
    succ(Counter0, Counter),
    false.

next_side(white, black).
next_side(black, white).

counter(white,  S, S).
counter(black, S0, S) :-
    succ(S0, S).

'@king'(BB0, BB) :-
    integer_shr(9, BB0, BB1),
    file(7, BB2), integer_and(BB2, BB1, 0),
    full(Full), integer_and(Full, BB1, BB), dif(BB, 0).
'@king'(BB0, BB) :-
    integer_shr(8, BB0, BB1),
    full(Full), integer_and(Full, BB1, BB), dif(BB, 0).
    % integer_shr(8, BB0, BB), dif(BB, 0).
'@king'(BB0, BB) :-
    integer_shr(7, BB0, BB1),
    file(0, BB2), integer_and(BB2, BB1, 0),
    full(Full), integer_and(Full, BB1, BB), dif(BB, 0).
'@king'(BB0, BB) :-
    integer_shr(1, BB0, BB1),
    file(7, BB2), integer_and(BB2, BB1, 0),
    full(Full), integer_and(Full, BB1, BB), dif(BB, 0).
'@king'(BB0, BB) :-
    integer_shl(1, BB0, BB1),
    file(0, BB2), integer_and(BB2, BB1, 0),
    full(Full), integer_and(Full, BB1, BB), dif(BB, 0).
'@king'(BB0, BB) :-
    integer_shl(7, BB0, BB1),
    file(7, BB2), integer_and(BB2, BB1, 0),
    full(Full),
    integer_and(Full, BB1, BB3), dif(BB3, 0),
    integer_and(Full, BB3,  BB), dif( BB, 0).
'@king'(BB0, BB) :-
    integer_shl(8, BB0, BB1),
    full(Full), integer_and(Full, BB1, BB), dif(BB, 0).
'@king'(BB0, BB) :-
    integer_shl(9, BB0, BB1),
    file(0, BB2), integer_and(BB2, BB1, 0),
    full(Full),
    integer_and(Full, BB1, BB3), dif(BB3, 0),
    integer_and(Full, BB3,  BB), dif( BB, 0).

'@queen'(BB0, BB) :-
    '@rook'(BB0, BB).
'@queen'(BB0, BB) :-
    '@bishop'(BB0, BB).

'@rook'(BB0, BB) :-
    full(Full), integer_xor(Full, BB0, BB1),
    rank(_, BB2), integer_and(BB1, BB2, BB3), integer_ct1(BB3, 7),
    file(_, BB4), integer_and(BB1, BB4, BB5), integer_ct1(BB5, 7),
    !,
    integer_xor(BB3, BB5, BB6),
    sqr(_, BB),
    integer_and(BB6, BB, BB).

'@bishop'(BB0, BB) :-
    false.

bits(put, Bs, BB) :-
    list_reversed(Bs, Rs),
    list_foldl(bit(put), Rs, 0, BB).
bits(get, BB, Bs) :-
    list_foldl(bit(get), Bs, BB, 0).

bit(put, B, S0, S) :-
    % S is (S0<<1)\/B.
    integer_shl(1, S0, S1),
    integer_ior(B, S1, S).
bit(get, B, S0, S) :-
    % S is S0>>1, B is S0/\1.
    integer_shr(1, S0, S),
    integer_and(1, S0, B).

coordinates(Cs) :-
    findall(C, coordinate(C), Cs).

coordinate(C) :-
    list_element("12345678", R),
    list_element("abcdefgh", F),
    atom_concat(F, R, C).

'@bitboard_coordinate_square'(C, I) :-
    call_nth(coordinate(C0), I0),
    succ(I, I0),
    C = C0.

term_expansion(coordinate_square) -->
    findall(coordinate_square(C, I), '@bitboard_coordinate_square'(C, I)).
% term_expansion(coordinate_square) -->
%     { coordinates(Cs) }, findall(coordinate_square(C, I), list_nth0(I, Cs, C)).

% term_expansion(coordinate_square, Ts0, Ts) :-
%     findall(
%         coordinate_square(C, I), '@bitboard_coordinate_square'(C, I), Ts0, Ts
%     ).

coordinate_square.

bitboard_print(BB) -->
    { list_length(Bs, 64), list_foldl(bit, Bs, BB, 0) },
    map(identity, Bs).

bitboard_portray(So, BB) :-
    bitboard(BB),
    list_length(Ranks0, 8),
    list_map(list_equisized(Ranks0), Ranks0),
    phrase(map(map(identity), Ranks0), Bs),
    bits(get, BB, Bs),
    bits(put, Bs, BB),
    list_reversed(Ranks0, Ranks),
    list_map(portray_clause(So), Ranks).

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


:- library("format").

test :-
    false,
    % list_element([0,1,2,4,0x8000000000000000,-1,_], BB), bitboard(BB),
    % file(N0, BB0), N = file(N0),
    % rank(N0, BB0), N = rank(N0),
    coordinate_square(N, N0), sqr(N0, BB0),
    not(BB0, BB),
    nl, portray_clause(user_output, N),
    bitboard_portray(user_output, BB),
    false.
test :-
    false,
    coordinates(Cs),
    portray_clause(user_output, Cs),
    false.
test :-
    % false,
    coordinate_square(N, N0), sqr(N0, BB0),
    '@king'(BB0, BB),
    portray_clause(user_output, N),
    bitboard_portray(user_output, BB0), nl,
    bitboard_portray(user_output, BB), nl,
    false.
test :-
    phrase(fen(Fs), "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"),
    portray_clause(user_output, Fs),
    false.
test :-
    false,
    phrase(map(identity, Cs), "1 ", " "),
    number_chars(N, Cs),
    false.
