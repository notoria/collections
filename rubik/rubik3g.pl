% Sides.

r([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           Y0, Y1, O2,
            Y3, Y4, O5,
            Y6, Y7, O8,
G0, G1, G2, O0, O1, W0, B6, B3, B0, Y8, R1, R2,
G3, G4, G5, O3, O4, W1, B7, B4, B1, Y5, R4, R5,
G6, G7, G8, O6, O7, W2, B8, B5, B2, Y2, R7, R8,
                        R6, R3, R0,
                        W3, W4, W5,
                        W6, W7, W8]).

l([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           R8, Y1, Y2,
            R5, Y4, Y5,
            R2, Y7, Y8,
G6, G3, G0, Y0, O1, O2, B0, B1, B2, R0, R1, W8,
G7, G4, G1, Y3, O4, O5, B3, B4, B5, R3, R4, W7,
G8, G5, G2, Y6, O7, O8, B6, B7, B8, R6, R7, W6,
                        W0, W1, W2,
                        W3, W4, W5,
                        O0, O3, O6]).

u([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           Y6, Y3, Y0,
            Y7, Y4, Y1,
            Y8, Y5, Y2,
O0, O1, O2, B0, B1, B2, R0, R1, R2, G0, G1, G2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8]).

d([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
R6, R7, R8, G6, G7, G8, O6, O7, O8, B6, B7, B8,
                        W6, W3, W0,
                        W7, W4, W1,
                        W8, W5, W2]).

f([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           Y0, Y1, Y2,
            Y3, Y4, Y5,
            G8, G5, G2,
G0, G1, W6, O6, O3, O0, Y6, B1, B2, R0, R1, R2,
G3, G4, W3, O7, O4, O1, Y7, B4, B5, R3, R4, R5,
G6, G7, W0, O8, O5, O2, Y8, B7, B8, R6, R7, R8,
                        B0, W1, W2,
                        B3, W4, W5,
                        B6, W7, W8]).

b([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           B2, B5, B8,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
Y2, G1, G2, O0, O1, O2, B0, B1, W2, R6, R3, R0,
Y1, G4, G5, O3, O4, O5, B3, B4, W5, R7, R4, R1,
Y0, G7, G8, O6, O7, O8, B6, B7, W8, R8, R5, R2,
                        W0, W1, G6,
                        W3, W4, G3,
                        W6, W7, G0]).


% Axes.

x([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           O0, O1, O2,
            O3, O4, O5,
            O6, O7, O8,
G2, G5, G8, W6, W3, W0, B6, B3, B0, Y8, Y7, Y6,
G1, G4, G7, W7, W4, W1, B7, B4, B1, Y5, Y4, Y3,
G0, G3, G6, W8, W5, W2, B8, B5, B2, Y2, Y1, Y0,
                        R6, R3, R0,
                        R7, R4, R1,
                        R8, R5, R2]).

y([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           Y6, Y3, Y0,
            Y7, Y4, Y1,
            Y8, Y5, Y2,
O0, O1, O2, B0, B1, B2, R0, R1, R2, G0, G1, G2,
O3, O4, O5, B3, B4, B5, R3, R4, R5, G3, G4, G5,
O6, O7, O8, B6, B7, B8, R6, R7, R8, G6, G7, G8,
                        W2, W5, W8,
                        W1, W4, W7,
                        W0, W3, W6]).

z([         Y0, Y1, Y2,
            Y3, Y4, Y5,
            Y6, Y7, Y8,
G0, G1, G2, O0, O1, O2, B0, B1, B2, R0, R1, R2,
G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
                        W0, W1, W2,
                        W3, W4, W5,
                        W6, W7, W8],
[           G6, G3, G0,
            G7, G4, G1,
            G8, G5, G2,
W8, W7, W6, O6, O3, O0, Y6, Y3, Y0, R2, R5, R8,
W5, W4, W3, O7, O4, O1, Y7, Y4, Y1, R1, R4, R7,
W2, W1, W0, O8, O5, O2, Y8, Y5, Y2, R0, R3, R6,
                        B0, B1, B2,
                        B3, B4, B5,
                        B6, B7, B8]).


% Tests.

test_variables :-
    map(test_variables, [r, u, f, l, d, b, x, y, z]).

test_variables(G) :-
    call(G, C0, C),
    term_variables(C0, Vs0),
    term_variables(C, Vs),
    term_variables(Vs0+Vs, Ws),
    same_length(Vs0, Ws),
    same_length(Vs, Ws), !.
test_variables(G) :-
    write('Bad: '), writeq(G), nl.

test_rotation(X, Y, Z) :-
    call(X, C0, C1),
    call(Y, C1, C2),
    call(X, C3, C2),
    call(Z, C0, C),
    % writeq([C, C3]), nl,
    C == C3.

test_rotation :-
    test_rotation(y, f, r),
    test_rotation(y, r, b),
    test_rotation(y, b, l),
    test_rotation(y, l, f),

    test_rotation(x, u, f),
    test_rotation(x, f, d),
    test_rotation(x, d, b),
    test_rotation(x, b, u),

    test_rotation(z, r, u),
    test_rotation(z, u, l),
    test_rotation(z, l, d),
    test_rotation(z, d, r),

    test_rotation(x, y, z),
    test_rotation(y, z, x),
    test_rotation(z, x, y).


% Application.

check(l, r) :- !, false.
check(d, u) :- !, false.
check(b, f) :- !, false.
check(R, R) :- !, false.
check(_, _).

rotations([]).
rotations([R-N|Rs]) :-
    element("rufldb", R),
    element([1,2,3], N),
    rotations_(Rs, R).

rotations_([], _).
rotations_([R-N|Rs], R0) :-
    element("rufldb", R),
    % R0 \= R,
    check(R0, R),
    element([1,2,3], N),
    rotations_(Rs, R).

rotate(R-N, C0, C) :-
    rotate_(N, R, C0, C).

rotate_(1, R, C0, C) :-
    call(R, C0, C).
rotate_(2, R, C0, C) :-
    call(R, C0, C1),
    call(R, C1, C).
rotate_(3, R, C0, C) :-
    % call(R, C0, C1),
    % call(R, C1, C2),
    % call(R, C2, C).
    call(R, C, C0).

run :-
    % C0 =
    %     [           Y0, S0, Y2,
    %                 Y3, Y4, S1,
    %                 Y6, Y7, Y8,
    %      _,  _,  _,  _,  _,  _,  _, S3,  _,  _, S2,  _,
    %     G3, G4, G5, O3, O4, O5, B3, B4, B5, R3, R4, R5,
    %     G6, G7, G8, O6, O7, O8, B6, B7, B8, R6, R7, R8,
    %                             W0, W1, W2,
    %                             W3, W4, W5,
    %                             W6, W7, W8],
    C0 =
        [        y, _, y,
                 y, y, _,
                 y, y, y,
        _, _, _, _, _, _, _, y, _, _, y, _,
        g, g, g, o, o, o, b, b, b, r, r, r,
        g, g, g, o, o, o, b, b, b, r, r, r,
                          w, w, w,
                          w, w, w,
                          w, w, w],
    C =
        [        y, y, y,
                 y, y, y,
                 y, y, y,
        _, _, _, _, _, _, _, _, _, _, _, _,
        g, g, g, o, o, o, b, b, b, r, r, r,
        g, g, g, o, o, o, b, b, b, r, r, r,
                          w, w, w,
                          w, w, w,
                          w, w, w],
    % length(Ys, 9),
    % length(Fs, 24),
    length(Rs, N),
    N @> 8,
    writeq(N), nl,
    rotations(Rs),
    foldl(rotate, Rs, C0, C1),
    % Verify.
    % append(Ys, _, C1),
    % map(==(y), Ys),
    % append(_, Fs, C1),
    % Fs == [g, g, g, o, o, o, b, b, b, r, r, r,
    %        g, g, g, o, o, o, b, b, b, r, r, r,
    %        w, w, w, w, w, w, w, w, w],
    subsumes_term(C, C1),
    writeq([N, Rs]), nl,
    false.

run(M) :-
    cases(M, C0, C),
    length(Rs, N),
    writeq(N), nl,
    rotations(Rs),
    foldl(rotate, Rs, C0, C1),
    subsumes_term(C, C1),
    writeq([N, Rs]), nl,
    false.

run0 :-
    length(C0, 54),
    length(Rs0, 6),
    N = 1048576,
    call_nth(rotations(Rs0), N),
    foldl(rotate, Rs0, C0, C),
    writeq([N, Rs0, C0, C]), nl,
    length(Rs, 6),
    rotations(Rs),
    foldl(rotate, Rs, C0, C1),
    subsumes_term(C, C1),
    writeq([Rs, C0, C, C1]), nl,
    false.

cases(
    0,
    [        _, _, _,
             y, y, y,
             _, _, _,
    _, _, _, _, y, _, _, _, _, _, y, _,
    g, g, g, o, o, o, b, b, b, r, r, r,
    g, g, g, o, o, o, b, b, b, r, r, r,
                      w, w, w,
                      w, w, w,
                      w, w, w],
    [        _, y, _,
             y, y, y,
             _, y, _,
    _, _, _, _, _, _, _, _, _, _, _, _,
    g, g, g, o, o, o, b, b, b, r, r, r,
    g, g, g, o, o, o, b, b, b, r, r, r,
                      w, w, w,
                      w, w, w,
                      w, w, w]
).
/*
[9,[r-2,b-2,l-3,b-3,l-1,b-2,r-3,b-1,r-3]]
[9,[r-3,f-3,r-2,d-2,l-2,b-3,l-2,d-2,r-3]]
[9,[r-3,d-2,l-2,f-3,l-2,d-2,r-2,b-3,r-3]]
[9,[r-3,d-2,l-2,b-3,u-2,l-2,d-2,f-3,r-3]]
[9,[r-3,b-3,d-2,l-2,u-2,f-3,l-2,d-2,r-3]]

*/
% x L2 U2 R' U' R U2 L' U L' x'
% L2 F2 R' F' R F2 L' F L'
% x L2 U2 R' U' R U2 L' U L' x'
% x [L2 [U2 (R' U' R U) U2] (U' L' U L) L2] x'
cases(
    1,
    [        y, _, y,
             y, y, _,
             y, y, y,
    _, _, _, _, _, _, _, y, _, _, y, _,
    g, g, g, o, o, o, b, b, b, r, r, r,
    g, g, g, o, o, o, b, b, b, r, r, r,
                      w, w, w,
                      w, w, w,
                      w, w, w],
    [        y, y, y,
             y, y, y,
             y, y, y,
    _, _, _, _, _, _, _, _, _, _, _, _,
    g, g, g, o, o, o, b, b, b, r, r, r,
    g, g, g, o, o, o, b, b, b, r, r, r,
                      w, w, w,
                      w, w, w,
                      w, w, w]
).
