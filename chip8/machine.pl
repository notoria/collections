% Source: https://tobiasvl.github.io/blog/write-a-chip-8-emulator/
% Source: https://multigesture.net/articles/how-to-write-an-emulator-chip-8-interpreter/
% Source: http://devernay.free.fr/hacks/chip8/C8TECH10.HTM#0.1
% Source: https://github.com/mattmikolay/chip-8/wiki/Mastering-CHIP%E2%80%908
:- library("list").
:- library("dcg").
:- library("pio").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

%arg0(N0, T, A) :-
%    sub(1, N0, N),
%    arg(N, T, A).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

skip(S) --> call('$list_skip_max'(S, S)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Numeric.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

and(N, S0, S) :-
    '$integer_and'(N, S0, S).

shl(N, S0, S) :-
    '$integer_shl'(N, S0, S).

shr(N, S0, S) :-
    '$integer_shr'(N, S0, S).

min(M, S0, S) :-
    '$integer_min'(M, S0, S).
    % '$compare'(_, M, S0, S, _).

add(N, S0, S) :-
    '$integer_add'(N, S0, S).

sub(N, S0, S) :-
    '$integer_add'(N, S, S0).

opposite(S0, S) :-
    '$integer_add'(S0, S, 0).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Decoder.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

decode(Word) -->
    { variable(Word) }, !,
    { throw(error(instantiation_error,decode//1)) }.
decode(Word) -->
    { \+ integer(Word) }, !,
    { throw(error(type_error(integer,Word),decode//1)) }.
decode(Word) -->
    { list_element([Word@<0,Word@>0xffff], G_0), call(G_0) }, !,
    { throw(error(domain_error(word,Word),decode//1)) }.
%decode(0x0nnn) --> [execute(NNN)].
decode(0x00e0) -->
    !,
    [clear].
decode(0x00ee) -->
    !,
    [return].
decode(Word) -->
    { Word @>= 0x0000, Word @< 0x1000 }, !,
    { throw(error(unimplementation(Word),decode//1)) }.
decode(Word) -->
    % { shr(12, Word, 0x1) }, !,
    { Word @>= 0x1000, Word @< 0x2000 }, !,
    { and(0xfff, Word, NNN) },
    [jmp(n(NNN))].
%decode(0x2nnn) --> [call(n(NNN))].
decode(Word) -->
    % { shr(12, Word, 0x2) }, !,
    { Word @>= 0x2000, Word @< 0x3000 }, !,
    { and(0xfff, Word, NNN) },
    [call(n(NNN))].
%decode(0x3xnn) --> [seq(v(X),n(NN))].
decode(Word) -->
    % { shr(12, Word, 0x3) }, !,
    { Word @>= 0x3000, Word @< 0x4000 }, !,
    {   and(0xff, Word, NN),
        shr(8, Word, W0),
        and(0xf, W0, X)
    },
    [seq(v(X),n(NN))]. % skip
%decode(0x4xnn) --> [sne(v(X),n(NN))].
decode(Word) -->
    % { shr(12, Word, 0x4) }, !,
    { Word @>= 0x4000, Word @< 0x5000 }, !,
    {   and(0xff, Word, NN),
        shr(8, Word, W0),
        and(0xf, W0, X)
    },
    [sne(v(X),n(NN))]. % skip
%decode(0x5xy0) --> [seq(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x5) }, !,
    { Word @>= 0x5000, Word @< 0x6000, and(0xf, Word, 0x0) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [seq(v(X),v(Y))]. % skip
%decode(0x9xy0) --> [sne(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x9) }, !,
    { Word @>= 0x9000, Word @< 0xa000, and(0xf, Word, 0x0) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [sne(v(X),v(Y))]. % skip
%decode(0x6xnn) --> [set(v(X),n(NN))].
decode(Word) -->
    % { shr(12, Word, 0x6) }, !,
    { Word @>= 0x6000, Word @< 0x7000 }, !,
    {   and(0xff, Word, NN),
        shr(8, Word, W0),
        and(0xf, W0, X)
    },
    [set(v(X),n(NN))].
%decode(0x7xnn) --> [add(v(X),n(NN))].
decode(Word) -->
    % { shr(12, Word, 0x7) }, !,
    { Word @>= 0x7000, Word @< 0x8000 }, !,
    {   and(0xff, Word, NN),
        shr(8, Word, W0),
        and(0xf, W0, X)
    },
    [add(v(X),n(NN))].
%decode(0x8xy0) --> [set(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x0) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [set(v(X),v(Y))].
%decode(0x8xy1) --> [or(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x1) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [or(v(X),v(Y))].
%decode(0x8xy2) --> [and(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x2) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [and(v(X),v(Y))].
%decode(0x8xy3) --> [xor(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x3) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [xor(v(X),v(Y))].
%decode(0x8xy4) --> [add(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x4) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [add(v(X),v(Y))].
%decode(0x8xy5) --> [sub(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x5) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [sub(v(X),v(Y))].
%decode(0x8xy7) --> [sub(v(X),v(Y),v(X))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x7) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [sub(v(X),v(Y),v(X))].
%decode(0x8xy6) --> [shr(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0x6) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [shr(v(X),v(Y))].
%decode(0x8xye) --> [shl(v(X),v(Y))].
decode(Word) -->
    % { shr(12, Word, 0x8) }, !,
    { Word @>= 0x8000, Word @< 0x9000, and(0xf, Word, 0xe) }, !,
    {   shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [shl(v(X),v(Y))].
%decode(0xannn) --> [set(n(NNN))].
decode(Word) -->
    % { shr(12, Word, 0xa) }, !,
    { Word @>= 0xa000, Word @< 0xb000 }, !,
    { and(0xfff, Word, NNN) },
    [set(n(NNN))].
%decode(0xbnnn) --> [jwo(n(NNN))].
decode(Word) -->
    % { shr(12, Word, 0xb) }, !,
    { Word @>= 0xb000, Word @< 0xc000 }, !,
    { and(0xfff, Word, NNN) },
    [jwo(n(NNN))].
%decode(0xcxnn) --> [rnd(v(X),n(NN))].
decode(Word) -->
    % { shr(12, Word, 0xc) }, !,
    { Word @>= 0xc000, Word @< 0xd000 }, !,
    {   and(0xff, Word, NN),
        shr(8, Word, W0),
        and(0xf, W0, X)
    },
    [rnd(v(X),n(NN))].
%decode(0xdxyn) --> [display(Vx,Vy,N)].
decode(Word) -->
    % { shr(12, Word, 0xd) }, !,
    { Word @>= 0xd000, Word @< 0xe000 }, !,
    {   and(0xf, Word, N),
        shr(4, Word, W0),
        and(0xf, W0, Y),
        shr(4, W0, W1),
        and(0xf, W1, X)
    },
    [display(v(X),v(Y),n(N))].
%decode(0xex9e) --> [skip_key(Vx)].
%decode(0xexa1) --> [skip_not_key(Vx)].
%decode(0xfx07) --> [store_timer(Vx)].
%decode(0xfx0a) --> [wait_key(Vx)].
%decode(0xfx15) --> [set_timer(Vx)].
%decode(0xfx18) --> [set_sound_timer(Vx)].
%decode(0xfx1e) --> [add(I,Vx)].
%decode(0xfx29) --> [pointer(I,Vx)].
%decode(0xfx33) --> [bcd(I,Vx)].
%decode(0xfx55) --> [save(X)].
%decode(0xfx65) --> [restore(X)].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

load(delay(Z))      --> state(s(Z,_,_,_,_,_,_,_,_)).
load(sound(Z))      --> state(s(_,Z,_,_,_,_,_,_,_)).
load(code(Z))       --> state(s(_,_,Z,_,_,_,_,_,_)).
load(stack(Z))      --> state(s(_,_,_,Z,_,_,_,_,_)).
load(counter(Z))    --> state(s(_,_,_,_,Z,_,_,_,_)).
load(index(Z))      --> state(s(_,_,_,_,_,Z,_,_,_)).
load(registers(Z))  --> state(s(_,_,_,_,_,_,Z,_,_)).
load(memory(Z))     --> state(s(_,_,_,_,_,_,_,Z,_)).
load(pixels(Z))     --> state(s(_,_,_,_,_,_,_,_,Z)).

store(delay(A))     --> state(s(_,B,C,D,E,F,G,H,I), s(A,B,C,D,E,F,G,H,I)).
store(sound(B))     --> state(s(A,_,C,D,E,F,G,H,I), s(A,B,C,D,E,F,G,H,I)).
store(code(C))      --> state(s(A,B,_,D,E,F,G,H,I), s(A,B,C,D,E,F,G,H,I)).
store(stack(D))     --> state(s(A,B,C,_,E,F,G,H,I), s(A,B,C,D,E,F,G,H,I)).
store(counter(E))   --> state(s(A,B,C,D,_,F,G,H,I), s(A,B,C,D,E,F,G,H,I)).
store(index(F))     --> state(s(A,B,C,D,E,_,G,H,I), s(A,B,C,D,E,F,G,H,I)).
store(registers(G)) --> state(s(A,B,C,D,E,F,_,H,I), s(A,B,C,D,E,F,G,H,I)).
store(memory(H))    --> state(s(A,B,C,D,E,F,G,_,I), s(A,B,C,D,E,F,G,H,I)).
store(pixels(I))    --> state(s(A,B,C,D,E,F,G,H,_), s(A,B,C,D,E,F,G,H,I)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    CHIP-8.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

executor -->
    fetch(I), !,
    execute(I),
    executor.
executor --> [].

fetch(I) -->
    load(counter(NNN)),
    load(code(Code)),
    { term_arg0(NNN, Code, I) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    CHIP-8's Instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute(clear) -->
    {   list_length(Row, 64),
        list_map(=(0), Row),
        list_length(Rows, 32),
        list_map(=(Row), Rows)
    },
    store(pixels(Rows)),
    { pixels(Rows) }.
%execute(clear) -->
%    {   findall(
%            Row, (length(Row, 64), list_map(=(0), Row), between(1, 32, _)), Rows
%        )
%    },
%    store(screen(Rows)).
execute(jump(NNN)) -->
    store(counter(NNN)).
execute(call(NNN)) -->
    load(counter(NNN0)),
    load(stack(Q)),
    store(stack([NNN0|Q])),
    store(counter(NNN)).
execute(return) -->
    load(stack([NNN|Q])),
    store(stack(Q)),
    store(counter(NNN)).
execute(display(X0,Y0,N)) -->
    % load(v(X0), X1), load(v(Y0), Y1),
    load(X0, X1), load(Y0, Y1),
    { and(0x3f, X1, X), and(0x1f, Y1, Y) },
    %{ '$integer_ddqr'(floor, X1, 64, _, X), '$integer_ddqr'(floor, Y1, 32, _, Y) },
    store(v(0xf), 0),
    load(index(I)),
    load(memory(M0)),
    {   list_length(Row, 8),
        list_length(Rows, N),
        list_map(list_equisized(Row), Rows),
        phrase(skip(I), M0, M),
        %'$skip_max_list'(I, I, M0, M),
        phrase(map(map(identity), Rows), M)
    },
    map(draw(X, Y), Rows),
    load(pixels(Pixels)),
    { pixels(Pixels) }.

draw(X, Y, Row0) -->
    {   list_foldl(call, [opposite,add(64),min(8)], X, N),
        list_length(Row, N),
        phrase(map(identity, Row), Row0, _)
    },
    load(pixels(Pss0)),
    {   list_length(Pss1, Y),
        list_append(Pss1, [Ps0|Pss2], Pss0),
        % phrase((skip(Y), [Ps0], ...), Pss0),
        list_length(Ps1, X),
        list_equisized(Row, Ps2),
        list_append([Ps1,Ps2,Ps3], Ps0),
        list_map(and, Row, Ps2, Ps4),
        list_append([Ps1,Ps4,Ps3], Ps),
        list_append(Pss1, [Ps|Pss2], Pss)
        % phrase((take(Y), [Ps0], take(_)), Pss)
    },
    store(pixels(Pss)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Renderer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

pixels(Rows) :-
    list_nth0(V, Rows, Row),
    list_nth0(U, Row, Pixel),
    pixel(U, V, Pixel),
    false.
pixels(_) :-
    render.

pixel(X, Y, N) :-
    phrase_to_stream(pixel(X, Y, N), user_output).

render :-
    flush_stream(user_output).

% Renders EPS.

setup --> "\
/csquare {\n\
    newpath\n\
    0 0 moveto\n\
    0 1 rlineto\n\
    1 0 rlineto\n\
    0 -1 rlineto\n\
    closepath\n\
    setrgbcolor\n\
    fill\n\
} def\n\
/gsquare {\n\
    newpath\n\
    0 0 moveto\n\
    0 1 rlineto\n\
    1 0 rlineto\n\
    0 -1 rlineto\n\
    closepath\n\
    setgray\n\
    fill\n\
} def\n\
/p {\n\
    gsave\n\
    translate\n\
    gsquare\n\
    grestore\n\
} def\n\
7.5 dup scale\n\
".

pixel(X, Y, NN) -->
    {   % '$integer_ddqr'(floor, NN, 256, C, _),
        % number_chars(NN, Cs0), list_append(Cs0, ".0", Cs1), number_chars(C0, Cs1),
        '$number_convert'(float, NN, C0),
        '$float_mul'(256.0, C, C0),
        list_map(number_chars, [X,Y,C], [Xs,Ys,Cs])
    },
    map(identity, Cs), " ", map(identity, Xs), " ", map(identity, Ys), " ",
    "p\n".

%pixel_(X, Y, NN) -->
%    "gsave\n",
%    {   '$integer_float'(NN, C0),
%        '$integer_ddq'(C0, 256.0, C),
%        list_map(integer_chars, [X,Y,C], [Xs,Ys,Cs])
%    },
%    map(identity, Xs), " ", map(identity, Ys), " ", "translate\n",
%    map(identity, Cs), " ", "gsquare\n",
%    "grestore\n".

show --> "show\n".

cmd(Stream, G__0) :-
    phrase_to_stream(G__0, Stream).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

test :-
    false,
    phrase_to_stream(setup, user_output),
    flush_stream(user_output),
    (   between(0, 63, X),
        between(0, 31, Y),
        cmd(user_output, pixel(X,Y,0)),
        false
    ;   true
    ),
    flush_stream(user_output),
    get_char(user_input, _), false,
    Pixels = [
        pixel( 0, 0,0x7f),pixel( 1, 1,0x00),pixel( 2, 2,0x00),
        pixel(63, 0,0x00),pixel(62, 1,0x00),pixel(61, 2,0x00),
        pixel(63,31,0x00),pixel(62,30,0x00),pixel(61,29,0x00),
        pixel( 0,31,0x00),pixel( 1,30,0x00),pixel( 2,29,0x00)
    ],
    list_map(cmd(user_output), Pixels),
    flush_stream(user_output),
    get_char(user_input, _).
test :-
    % false,
    phrase_to_stream(setup, user_output),
    phrase(
        map(execute, [
            clear,
            draw( 0, 0,0x1f),draw( 1, 1,0x7f),draw( 2, 2,0x7f),
            draw(63, 0,0x7f),draw(62, 1,0x7f),draw(61, 2,0x7f),
            draw(63,31,0x7f),draw(62,30,0x7f),draw(61,29,0x7f),
            draw( 0,31,0x7f),draw( 1,30,0x7f),draw( 2,29,0x7f)
        ]),
        _,
        _
    ),
    get_char(user_input, _).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    $ ordines -t halt -l machine.pl -g test | gs -dNOPROMPT -g640x320 -r96 -q
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */
