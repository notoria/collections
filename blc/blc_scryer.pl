% :- use_module(library(debug)).
:- use_module(library(iso_ext)).
:- use_module(library(dcgs)).
:- use_module(library(lists), [append/2,append/3,length/2,maplist/2,member/2,same_length/2]).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].


count(N0, N) --> { N0 == N }, !, "0".
count(N, N) --> "0".
count(N0, N) --> "1", { N1 is N0 + 1 }, count(N1, N).

% variable(N) --> "1", count(0, M), ({ N == M } -> ! ; { N = M }).
% variable(N) --> "1", seq(Cs), "0", { maplist(=('1'), Cs), length(Cs, N) }.
variable(N) --> "1", count(0, N).
lambda(E) --> "00", expr(E).
application(E0, E1) --> "01", expr(E0), expr(E1).

% De Bruijn index.
expr(v(N)) --> variable(N).
expr(l(E)) --> lambda(E).
expr(a(E0,E1)) --> application(E0, E1).


% Local variable of the argument.
'@shift'(_, >, v(N), v(N)).
% Global variable of the argument.
'@shift'(M, =, v(N0), v(N)) :-
    N is M+N0.
% Global variable of the argument.
'@shift'(M, <, v(N0), v(N)) :-
    N is M+N0.

%% Local variable of the argument.
%shift(M, L, v(N0), v(N)) :-
%    N0 @< L, !,
%    N = N0.
%% Global variable of the argument.
%shift(M, L, v(N0), v(N)) :-
%    N0 @>= L, !,
%    N is M+N0.
shift(M, L, v(N0), v(N)) :-
    compare(O, L, N0),
    '@shift'(M, O, v(N0), v(N)).
shift(M, L0, l(E0), l(E)) :-
    succ(L0, L),
    shift(M, L, E0, E).
shift(M, L, a(E0,A0), a(E,A)) :-
    shift(M, L, E0, E),
    shift(M, L, A0, A).


% Local variable.
'@substitute'(>, _, v(N), v(N)).
% Variable to substitute.
'@substitute'(=, E0, v(N), E) :-
    shift(N, 0, E0, E).
% Global variable.
'@substitute'(<, _, v(N0), v(N)) :-
    succ(N, N0).

substitute(Z, L, v(N), E) :-
    compare(R, L, N),
    '@substitute'(R, Z, v(N), E).
substitute(Z, L0, l(E0), l(E)) :-
    succ(L0, L),
    substitute(Z, L, E0, E).
substitute(Z, L, a(E0,A0), a(E,A)) :-
    substitute(Z, L, E0, E),
    substitute(Z, L, A0, A).


'@reduce_application'(A0, v(N), a(v(N),A)) :-
    reduce(A0, A).
'@reduce_application'( A, l(E0), E) :-
    substitute(A, 0, E0, E).
'@reduce_application'( A, l(E0), a(l(E),A)) :-
    reduce(E0, E).
'@reduce_application'(A0, l(E), a(l(E),A)) :-
    reduce(A0, A).
'@reduce_application'( A, a(E1,A1), a(E,A)) :-
    reduce(a(E1,A1), E).
'@reduce_application'(A0, a(E1,A1), a(a(E1,A1),A)) :-
    reduce(A0, A).

% reduce(v(N), v(N)).
reduce(l(E0), l(E)) :-
    reduce(E0, E).
reduce(a(E0,A0), E) :-
    '@reduce_application'(A0, E0, E).


evaluate(D0, E0, E) :-
    succ(D, D0),
    Es = [_|_],
    findall(E1, reduce(E0, E1), Es), !,
    member(E1, Es),
    evaluate(D, E1, E).
evaluate(_D, E0, E) :-
    \+ reduce(E0, _),
    E = E0.

print(v(N)) --> { number_chars(N, Cs) }, seq(Cs).
print(a(E0,E1)) --> paren0(E0), paren1(E1).
print(l(E)) --> "\\", print(E).

paren0(v(N)) --> print(v(N)).
paren0(a(E0,E1)) --> print(a(E0,E1)).
paren0(l(E)) --> "(", print(l(E)), ")".

paren1(v(N)) --> print(v(N)).
paren1(a(E0,E1)) --> "(", print(a(E0,E1)), ")".
paren1(l(E)) --> "(", print(l(E)), ")".


:- use_module(library(format)).

test :-
    % \0
    I = "0010",
    % \\1
    K = "0000110",
    % \\\20(10)
    % \x\y\z x z (y z)
    % S = "00 00 00 01 01 1110 10 01 110 10",
    S = "00000001011110100111010",
    % \(\1(00))(\1(00))
    % Y = "00 01  00 01 110 01 10 10  00 01 110 01 10 10",
    Y = "000100011100110100001110011010",
    T = K, % One.
    % \\0
    % append(["01", K, I], F), % F = "000010",
    % Cs0 = F,
    F = "000010", % Zero.
    % append(["01", "01", S, K, K], I), % I = "0010",
    Zero = F,
    % One = K,
    % \\10
    One = "00000111010",
    % \\1(10)
    Two = "0000011100111010",
    % \\\1(210)
    Succ = "00 00 00 01 110 01 01 1110 110 10",
    % \\\\3(21)0
    Mult = "0000000001011111001111011010",
    % \\01
    Exp = "00000110110",
    % \\\2(\\0(13))(\1)(\0)
    % Pred = "00 00 00 01 01 01  1110  00 00 01 10 01 110 11110  00 110  00 10",
    Pred = "0000000101011110000001100111011110001100010",
    % \0(\(\\0))(\\1)
    % IsZero = "00 01 01 10 00 00 00 10 00 00 110",
    IsZero = "00010110000000100000110",
    % append(["01", Two, Two], Cs0), % Exp
    % append(["01", "01", Mult, Two, Two], Cs0),
    % append(["01", "01", Exp, Two, Two], Cs0),
    % \\1(1((\\1(10))10))
    % (\\1(10))10
    % "000001110011100101000001110011101011010"
    % Cs0 = "0101000001110011101011010",
    % \\1(1(1(10)))
    Four = "00000111001110011100111010",
    % append(["01", Y, Y], Cs0), % loops
    append([
        "00", "00", "01",
            "01",
                "01",
                    IsZero,
                    "10",
                One,
            "01",
                "01",
                    Mult,
                    "10",
                "01",
                    "110",
                    "01",
                        Pred,
                        "10"], _F),
    % member(Cs0, [IsZero, One, Mult, Pred, _F]),
    % append(["01", "01", Y, _F, Two], Cs0),
    append(["01", "01", Y, _F, Four], Cs0),
    % TwentyFour = "000001110011100111001110011100111001110011100111001110011100111001110011100111001110011100111001110011100111001110011100111010",
    % append(["01", "01", Y, _F, TwentyFour], Cs0),
    % append(["01", "01", Y, T, Four], Cs0), % loops
    % append(["01", "01", "01", IsZero, Zero, Four, Two], Cs0),
    % append(["01", "01", T, Two, Four], Cs0),
    _Four = "0000011100100010101010001000001010100010110000000100000110100000011101001010000000001011111001111011010100111001000000010101111000000110011101111000110001010011010000100000101010001011000000010000011010000001110100101000000000101111100111101101010011100100000001010111100000011001110111100011000101001101001000000010101111000000110011101111000110001000000111001110101110110010101000100000101010001011000000010000011010000001110100101000000000101111100111101101010011100100000001010111100000011001110111100011000101001101000010000010101000101100000001000001101000000111010010100000000010111110011110110101001110010000000101011110000001100111011110001100010100110100100000001010111100000011001110111100011000100100000001010111100000011001110111100011000100000011100111010110",
    % Cs0 = _Four,
    same_length(Cs0, _),
    phrase(expr(E0), Cs0),
    portray_clause(user_output, Cs0),
    once((
        length(_, _K),
        portray_clause(user_output, _K),
        evaluate(_K, E0, E)
    )),
    % reduce(E0, E),
        portray_clause(user_output, E),
    phrase(expr(E), Cs1),
    phrase(print(E), Cs),
    portray_clause(user_output, Cs1),
    maplist(maplist(put_char(user_output)), [Cs,"\n"]),
    loop(E0, E).
    % phrase(expr(E), Cs),
    % portray_clause(user_output, Cs).

loop(E0, E1) :-
    E0 \= E1,
    reduce(E1, E),
    phrase(print(E), Cs),
    maplist(maplist(put_char(user_output)), [Cs,"\n"]),
    loop(E1, E).

/*
S = \\\20(10)
K = \\1
SKK = (\\\20(10))(\\1)(\\1)
    = (\\(\\1)0(10))(\\1)
    = (\\(\1)(10))(\\1)
    = (\\0)(\\1)
    = \0
% */

% cat self.blc | tr -cd "01"
