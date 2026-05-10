:- library("dcg").
:- library("list").
:- library("format").

% sha1_h0(0x67452301).
% sha1_h1(0xEFCDAB89).
% sha1_h2(0x98BADCFE).
% sha1_h3(0x10325476).
% sha1_h4(0xC3D2E1F0).

% sha1_h0('01100111010001010010001100000001') % 0x67452301
% sha1_h1('11101111110011011010101110001001') % 0xEFCDAB89
% sha1_h2('10011000101110101101110011111110') % 0x98BADCFE
% sha1_h3('00010000001100100101010001110110') % 0x10325476
% sha1_h4('11000011110100101110000111110000') % 0xC3D2E1F0

sha1_h0([0,1,1,0,0,1,1,1,0,1,0,0,0,1,0,1,0,0,1,0,0,0,1,1,0,0,0,0,0,0,0,1]).
sha1_h1([1,1,1,0,1,1,1,1,1,1,0,0,1,1,0,1,1,0,1,0,1,0,1,1,1,0,0,0,1,0,0,1]).
sha1_h2([1,0,0,1,1,0,0,0,1,0,1,1,1,0,1,0,1,1,0,1,1,1,0,0,1,1,1,1,1,1,1,0]).
sha1_h3([0,0,0,1,0,0,0,0,0,0,1,1,0,0,1,0,0,1,0,1,0,1,0,0,0,1,1,1,0,1,1,0]).
sha1_h4([1,1,0,0,0,0,1,1,1,1,0,1,0,0,1,0,1,1,1,0,0,0,0,1,1,1,1,1,0,0,0,0]).

'@sha1_1'(B, N0, N) :-
    '$integer_and'(1, N0, B),
    '$integer_shr'(1, N0, N).

% 64-bit big-endian integer
'@sha1_1'(N, Bs) :-
    list_length(Bs0, 64),
    list_foldl('@sha1_1', Bs0, N, 0),
    list_reversed(Bs0, Bs).

'@sha1_0'(>, R0, Bs0, Bs) :-
    % R #= 448 - R0
    '$integer_add'(R, R0, 448),
    list_length(Bs1, R),
    list_append(Bs1, _, [0|Bs1]),
    list_append(Bs0, Bs1, Bs).
'@sha1_0'(=, 448, Bs, Bs).
'@sha1_0'(<, R0, Bs0, Bs) :-
    % R #= (512 - R0) + 448
    '$integer_add'(R, R0, 960),
    list_length(Bs1, R),
    list_append(Bs1, _, [0|Bs1]),
    list_append(Bs0, Bs1, Bs).

sha1(Bs0, Bs) :-
    list_length(Bs0, Bn0),
    '$integer_ddqr'(floor, Bn0, 512, _, R0),
    term_compare(O0, 448, R0),
    '@sha1_0'(O0, R0, Bs0, Bs1),
    '@sha1_1'(Bn0, Bs2),
    list_append(Bs1, Bs2, Bs3),
    list_length(Bs3, Bn3),
    '$integer_ddqr'(floor, Bn3, 512, Q3, _),
    list_length(Cs0, Q3),
    [C0|_] = Cs0,
    list_length(C0, 512),
    list_map(list_equisized(C0), Cs0),
    list_append(Cs0, Bs3),
    Bs = Cs0.
