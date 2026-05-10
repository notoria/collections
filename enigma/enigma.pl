:- library("dcg").
:- library("list").


% Implementation of the Enigma machine.
% Enigma simulator:
% https://people.physik.hu-berlin.de/~palloks/js/enigma/index_en.html
% https://cryptii.com/pipes/enigma-machine


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

add(N, S0, S) :-
    '$integer_add'(N, S0, S).

sub(N, S0, S) :-
    '$integer_add'(N, S, S0).

mod(N, S0, S) :-
    '$integer_ddqr'(floor, S0, N, _, S).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).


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

load(alphabet(Z))  --> state(s(Z,_,_,_,_)).
load(size(Z))      --> state(s(_,Z,_,_,_)).
load(plugboard(Z)) --> state(s(_,_,Z,_,_)).
load(rotors(Z))    --> state(s(_,_,_,Z,_)).
load(reflector(Z)) --> state(s(_,_,_,_,Z)).

store(alphabet(A))  --> state(s(_,B,C,D,E), s(A,B,C,D,E)).
store(size(B))      --> state(s(A,_,C,D,E), s(A,B,C,D,E)).
store(plugboard(C)) --> state(s(A,B,_,D,E), s(A,B,C,D,E)).
store(rotors(D))    --> state(s(A,B,C,_,E), s(A,B,C,D,E)).
store(reflector(E)) --> state(s(A,B,C,D,_), s(A,B,C,D,E)).

plugboard(Ps, L0, L) :-
    list_element(Ps, L0-L).
plugboard(_, L, L).

plugboard(C0, C) -->
    load(alphabet(Cs)),
    load(plugboard(Ps)),
    { plugboard(Ps, C0, C), list_map(list_element(Cs), [C0,C]), ! }.

% rotor(Table,Notches,Offset,Position)
rotate(fd, rotor(Table,_,Offset,Position), C0, C) -->
    load(alphabet(Alphabet)),
    {   list_length(Alphabet, Size),
        once(list_nth0(N0, Alphabet, C0)),
        add(Shift, Offset, Position),
        % Rotate
        % N1 = (N0 + Shift) mod Size,
        list_foldl(call, [add(Shift),mod(Size)], N0, N1),
        list_nth0(N1, Table, C1),
        once(list_nth0(N2, Alphabet, C1)),
        % N = (N2 - Shift) mod Size,
        list_foldl(call, [sub(Shift),mod(Size)], N2, N),
        list_nth0(N, Alphabet, C)
    }.
rotate(bd, rotor(Table,_,Offset,Position), C, C0) -->
    load(alphabet(Alphabet)),
    {   list_length(Alphabet, Size),
        once(list_nth0(N, Alphabet, C)),
        add(Shift, Offset, Position),
        % Rotate
        % N2 = (N + Shift) mod Size,
        list_foldl(call, [add(Shift),mod(Size)], N, N2),
        list_nth0(N2, Alphabet, C1),
        once(list_nth0(N1, Table, C1)),
        % N0 = (N1 - Shift) mod Size,
        list_foldl(call, [sub(Shift),mod(Size)], N1, N0),
        list_nth0(N0, Alphabet, C0)
    }.

reflector(Cs0, Cs, C0, C) :-
    '$nonvariable'(C0), !,
    list_nth0(N, Cs0, C0),
    list_nth0(N, Cs, C), !.
reflector(Cs0, Cs, C0, C) :-
    '$nonvariable'(C), !,
    list_nth0(N, Cs, C),
    list_nth0(N, Cs0, C0), !.

reflect(C0, C) -->
    load(alphabet(Cs0)),
    load(reflector(Cs)),
    { reflector(Cs0, Cs, C0, C) }.

notch(rotor(_,Notches,_,Position), I) :-
    list_element(Notches, Position), !,
    I = 1.
notch(_, 0).

rotate(N, I, rotor(Table,Notches,Offset,P0), rotor(Table,Notches,Offset,P)) :-
    list_foldl(call, [add(I),mod(N)], P0, P).

step_rotors -->
    load(size(N)),
    load(rotors(Rs0)),
    {   list_map(notch, Rs0, Is0),
        list_equisized(Is0, [_|Is1]),
        list_append(Is1, [_], Is0), Is2 = [1|Is1],
        list_append(Is1, [0], [_|Is3]), % No notch for the last one.
        % Is0 = [_|Is3], % Notch the last one too but wrong.
        Is4 = [0|Is3],
        list_map(add, Is2, Is4, Is),
        list_map(rotate(N), Is, Rs0, Rs)
    },
    store(rotors(Rs)).

% https://www.101computing.net/enigma/enigma-M3.html
step(C0, C) -->
    step_rotors,
    load(rotors(Rs)),
    { list_reversed(Rs, Is) },
    foldl(
        call,
        [   plugboard,
            foldl(rotate(fd), Rs),
            reflect,
            foldl(rotate(bd), Is),
            plugboard
        ],
        C0,
        C
    ).
    %plugboard(C0, C1).
    %foldl(rotate(fd), Rs0, C1, C2),
    %reflect(C2, C3),
    %foldl(rotate(bd), Rs, C3, C4),
    %plugboard(C4, C).
enigma(Cs0, Cs) --> map(step, Cs0, Cs).

%monitor(G__2, S0, S) -->
%    % { '$write_atomic'(user_output, ' '), writeq(S0) },
%    call(G__2, S0, S),
%    { writeq([G__2,S0,S]), nl }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Available settings for rotor and reflector.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% https://en.wikipedia.org/wiki/Enigma_rotor_details
% Id, Table, Ring setting, Notch.
rotor(i, "EKMFLGDQVZNTOWYHXUSPAIBRCJ", [16]).
rotor(ii, "AJDKSIRUXBLHWTMCQGZNPYFVOE", [4]).
rotor(iii, "BDFHJLCPRTXVZNYEIWGAKMUSQO", [21]).
rotor(iv, "ESOVPZJAYQUIRHXLNFTGKDCMWB", [9]).
rotor(v, "VZBRGITYUPSDNHLXAWMJQOFECK", [25]).
rotor(vi, "JPGVOUMFYQBENHZRDKASXLICTW", [12,25]).
rotor(vii, "NZJHGRCXMYSWBOUFAIVLPEKQDT", [12,25]).
rotor(viii, "FKQHTLXOCBJSPDZRAMEWNIUYGV", [12,25]).

reflector(b, "YRUHQSLDPXNGOKMIEBFZCWVJAT").
reflector(c, "FVPJIAOYEDRZXWGCTKUQSBNMHL").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Rotor settings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% rotor(Table,Notches,Position,Offset)
setting(rotor, ID, rotor(Table,Notches,_,_)) :-
    rotor(ID, Table, Notches).
setting(rotor_offset, Offset, rotor(_,_,Offset,_)).
setting(rotor_position, Position, rotor(_,_,_,Position)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Reflector settings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

setting(reflector, ID, reflector(Table)) :-
    reflector(ID, Table).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Machine settings.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

machine(Alphabet, Rotors, Offsets, Positions, R0, Ps) -->
    {   list_length(Alphabet, N),
        list_map(setting(rotor), Rotors, Rs1),
        list_map(setting(rotor_offset), Offsets, Rs1),
        list_map(setting(rotor_position), Positions, Rs1),
        list_reversed(Rs1, Rs),
        setting(reflector, R0, reflector(R))
    },
    load(alphabet(Alphabet)),
    load(size(N)),
    load(plugboard(Ps)),
    load(rotors(Rs)),
    load(reflector(R)).

% Rotors: rotor id
% Offsets: ring setting
% Positions: rotor offset
enigma3(Alphabet, Rotors, Offsets, Positions, Reflector, Plugboard, Cs0, Cs) -->
    machine(Alphabet, Rotors, Offsets, Positions, Reflector, Plugboard),
    map(step, Cs0, Cs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    false,
    Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
    phrase(machine(Alphabet, [i,ii,iii], [0,0,0], [0,0,0], b, []), _, [S0]),
    writeq(S0), nl,
    false.
test :-
    Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
    phrase(machine(Alphabet, [i,ii,iii], [0,0,0], [0,0,0], b, []), _, [S0]),
    phrase(load(rotors(Rs)), [S0], _),
    list_nth0(N, Rs, R),
    list_nth0(N, ['A'-'B','B'-'J','J'-'Z'], C0-C),
    phrase(rotate(fd, R, C0, C1), [S0], _),
    \+ C1 = C,
    writeq(rotate(C0, C1, C)), nl,
    false.
test :-
    Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
    phrase(machine(Alphabet, [i,ii,iii], [0,0,0], [0,0,0], b, []), _, [S0]),
    phrase(load(rotors(Rs)), [S0], _),
    list_nth0(N, Rs, R),
    list_nth0(N, ['A'-'B','B'-'J','J'-'Z'], C-C0),
    phrase(rotate(bd, R, C0, C1), [S0], _),
    \+ C1 = C,
    writeq(rotate(C0, C1, C)), nl,
    false.
test :-
    Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
    phrase(machine(Alphabet, [i,ii,iii], [0,0,0], [0,0,0], b, []), _, [S0]),
    C0 = 'Z',
    phrase(reflect(C0, C), [S0], _),
    \+ C = 'T',
    writeq(reflect(C0, C)), nl,
    false.
test :-
    Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
    '$get_chars'(user_input, _, Cs0, []),
    % '$args'(As),
    % list_append(_, ["--",Cs0|_], As),
    % list_length(Cs0, 1024),
    % list_map(=('A'), Cs0),
    once(
        phrase(
            % https://www.101computing.net/enigma/enigma-M3.html
            enigma3(Alphabet, [i,ii,iii], [0,0,0], [0,0,0], b, [], Cs0, Cs),
            % https://en.wikipedia.org/wiki/Enigma_rotor_details
            %enigma3(Alphabet, [i,ii,iii], [1,1,1], [0,0,0], b, [], Cs0, Cs),
            _,
            _
        )
    ),
    list_map(put_char(user_output), Cs).
