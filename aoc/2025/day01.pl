:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- include("tools").


rotation_from_chars([D|Ns], R) :-
    '@rotation_from_chars'(D, Ns, R).

'@rotation_from_chars'('L', Cs, l(N)) :-
    number_chars(N, Cs).
'@rotation_from_chars'('R', Cs, r(N)) :-
    number_chars(N, Cs).


rotate1(l(N1), s(N0,Z0), s(N,Z)) :-
    N is (N0-N1) mod 100,
    if_(N=0, Z is Z0+1, Z = Z0).
rotate1(r(N1), s(N0,Z0), s(N,Z)) :-
    N is (N0+N1) mod 100,
    if_(N=0, Z is Z0+1, Z = Z0).

part1 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/01"), !,
    phrase(map(line, Ls), Cs0),
    list_map(rotation_from_chars, Ls, Rs),
    list_foldl(rotate1, Rs, s(50,0), s(_,Password)),
    portray_clause(user_output, Password),
    false.

rotate2l(N1, s(N0,Z0), S) :-
    N3 is N1-1,
    N2 is (N0-1) mod 100,
    if_(N2=0, Z1 is Z0+1, Z1 = Z0),
    if_(N3=0, S = s(N2,Z1), rotate2l(N3, s(N2,Z1), S)).

rotate2r(N1, s(N0,Z0), S) :-
    N3 is N1-1,
    N2 is (N0+1) mod 100,
    if_(N2=0, Z1 is Z0+1, Z1 = Z0),
    if_(N3=0, S = s(N2,Z1), rotate2r(N3, s(N2,Z1), S)).

rotate2(l(N1), s(N0,Z0), s(N,Z)) :-
    rotate2l(N1, s(N0,Z0), s(N,Z)).
    %N is (N0-N1) mod 100,
    %Z is Z0+abs(N0-N1) div 100.
    %% if_(N=0, Z is Z1, Z = Z1).
rotate2(r(N1), s(N0,Z0), s(N,Z)) :-
    rotate2r(N1, s(N0,Z0), s(N,Z)).
    %N is (N0+N1) mod 100,
    %Z is Z0+abs(N0+N1) div 100.
    %% if_(N=0, Z is Z1, Z = Z1).

% slow?
part2 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/01"), !,
    phrase(map(line, Ls), Cs0),
    list_map(rotation_from_chars, Ls, Rs),
    list_foldl(rotate2, Rs, s(50,0), s(_,Password)),
    portray_clause(user_output, Password),
    false.
