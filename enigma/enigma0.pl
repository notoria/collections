:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).

% Implementation of the Enigma machine.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    States.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].
% state(S0, S), [S] --> [S0,S].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Enigma.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% s(Alphabet,Plugboard,Rotors,Reflector).

plugboard(Ps, L0, L) :-
    member(L0-L, Ps).
plugboard(_, L, L).

plugboard(C0, C) --> state(S),
    {   s(Alphabet, Ps, _, _) = S,
        (   nonvar(C0) ->
            member(C0, Alphabet)
        ;   nonvar(C) ->
            member(C, Alphabet)
        ),
        once(plugboard(Ps, C0, C))
    }.

rotate(R0, C0, C) --> state(S),
    {   s(Alphabet, _, _, _) = S,
        rotor(R, Table, I, _) = R0,
        length(Alphabet, Size),
        Shift is R - I,
        (   nonvar(C0) ->
            nth0(N0, Alphabet, C0),
            N1 is (N0 + Shift) mod Size,
            nth0(N1, Table, C1), % Permutation
            nth0(N2, Alphabet, C1),
            N is (N2 - Shift) mod Size,
            nth0(N, Alphabet, C)
        ;   nonvar(C) ->
            nth0(N, Alphabet, C),
            N2 is (N + Shift) mod Size,
            nth0(N2, Alphabet, C1),
            nth0(N1, Table, C1), % Permutation
            N0 is (N1 - Shift) mod Size,
            nth0(N0, Alphabet, C0)
        )
    }.

reflect(C0, C) --> state(S),
    {   s(Alphabet, _, _, reflector(_, Table)) = S,
        (   nonvar(C0) ->
            nth0(N0, Alphabet, C0),
            nth0(N0, Table, C)
        ;   nonvar(C) ->
            nth0(N, Table, C),
            nth0(N, Alphabet, C0)
        )
    }.

notch(_, _, [], []).
notch(N, I0, [rotor(R0, A, RS, Ts)|Rs0], [rotor(R, A, RS, Ts)|Rs]) :-
    (   member(R0, Ts) ->
        % Is at notch, turn the next rotor.
        I = 1
    ;   I = 0
    ),
    length(A, N),
    R is (R0 + I0) mod N,
    notch(N, I, Rs0, Rs).

step_rotors --> state(S0, S),
    {   s(Alphabet, Ps, Rs0, Table) = S0,
        length(Alphabet, N),
        notch(N, 1, Rs0, Rs),
        S = s(Alphabet, Ps, Rs, Table)
    }.

% https://www.101computing.net/enigma/enigma-M3.html
enigma3([], []) --> state(_).
enigma3([C0|Cs0], [C|Cs]) -->
    % state(S),
    % { format("State: ~q\n", [S]) },
    step_rotors,
    % { format("Input: ~w\n", [C0]) },
    state(s(_, _, [R0, R1, R2], _)),
    % { maplist(set_position, Ls, [R2, R1, R0]),
    %   % format("Rotors: ~q\n", [[R2, R1, R0]]),
    %   format("Rotors Position: ~q\n", [Ls]) },
    plugboard(C0, C1),
    % { format("Plugboard: ~w\n", [C1]) },
    rotate(R0, C1, C2),
    % { format("Rotor R: ~w\n", [C2]) },
    rotate(R1, C2, C3),
    % { format("Rotor M: ~w\n", [C3]) },
    rotate(R2, C3, C4),
    % { format("Rotor L: ~w\n", [C4]) },
    reflect(C4, C5),
    % { format("Reflector: ~w\n", [C5]) },
    rotate(R2, C6, C5), % Backward.
    % { format("Rotor L: ~w\n", [C6]) },
    rotate(R1, C7, C6), % Backward.
    % { format("Rotor M: ~w\n", [C7]) },
    rotate(R0, C8, C7), % Backward.
    % { format("Rotor R: ~w\n", [C8]) },
    plugboard(C8, C),
    % { format("------------------\n", []) },
    enigma3(Cs0, Cs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Available settings for rotor and reflector.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% https://en.wikipedia.org/wiki/Enigma_rotor_details
% Id, Table, Ring setting, Notch.
rotor(i, "EKMFLGDQVZNTOWYHXUSPAIBRCJ", _, [16]).
rotor(ii, "AJDKSIRUXBLHWTMCQGZNPYFVOE", _, [4]).
rotor(iii, "BDFHJLCPRTXVZNYEIWGAKMUSQO", _, [21]).
rotor(iv, "ESOVPZJAYQUIRHXLNFTGKDCMWB", _, [9]).
rotor(v, "VZBRGITYUPSDNHLXAWMJQOFECK", _, [25]).
rotor(vi, "JPGVOUMFYQBENHZRDKASXLICTW", _, [12,25]).
rotor(vii, "NZJHGRCXMYSWBOUFAIVLPEKQDT", _, [12,25]).
rotor(viii, "FKQHTLXOCBJSPDZRAMEWNIUYGV", _, [12,25]).

reflector(b, "YRUHQSLDPXNGOKMIEBFZCWVJAT").
reflector(c, "FVPJIAOYEDRZXWGCTKUQSBNMHL").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Rotor settings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

set_rotor(rotor(N, A, _, Ts), rotor(_, A, _, Ts)) :-
    (   rotor(N, A, _, Ts) ->
        true
    ;   ground([A, Ts])
    ).

set_position(N, rotor(N, _, _, _)).
set_rsetting(N, rotor(_, _, N, _)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Reflector settings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

set_reflector(reflector(N, A), reflector(N, A)) :-
    (   reflector(N, A) ->
        true
    ;   ground(A)
    ).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Machine settings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

machine(Rs0, Rss, Rps, R0, Ps, S0) :-
    maplist(set_rotor, Rs0, Rs1),
    maplist(set_position, Rps, Rs1),
    maplist(set_rsetting, Rss, Rs1),
    reverse(Rs1, Rs),
    set_reflector(R0, R),
    S0 = s(
        "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
        Ps,
        Rs,
        R
    ).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    % https://www.101computing.net/enigma/enigma-M3.html
    machine(
        [rotor(i, _, _, _), rotor(ii, _, _, _), rotor(iii, _, _, _)],
        [0, 0, 0], % Ring settings
        [0, 0, 0], % Offset
        reflector(b, _),
        [],
        S0
    ),
    % Test notch.
    % https://en.wikipedia.org/wiki/Enigma_rotor_details
    % machine(
    %     [rotor(i, _, _, _), rotor(ii, _, _, _), rotor(iii, _, _, _)],
    %     % [rotor(i, _, _, _), rotor(i, _, _, _), rotor(i, _, _, _)],
    %     [1, 1, 1], % Ring settings
    %     [0, 0, 20], % Offset
    %     reflector(b, _),
    %     [],
    %     S0
    % ),
    % once(phrase(enigma3("AA", Cs), [S0], [S])),
    once(phrase(enigma3("AAAAA", Cs), [S0], [S])),
    % once(phrase(enigma3("HELLOWORLD", Cs), [S0], [S])),
    nl,
    write(S0), nl,
    write(S), nl, nl,
    write(Cs), nl.
