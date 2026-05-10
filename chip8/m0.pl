% Source: https://tobiasvl.github.io/blog/write-a-chip-8-emulator/
:- library("dcg").
:- library("pio").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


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
decode(0x00e0) -->
    !,
    [clear].
decode(0x00ee) -->
    !,
    [return].
decode(Word) -->
    { Word @> 0x0000, Word @< 0x1000 }, !,
    { throw(error(unimplementation(Word),decode//1)) }.
decode(Word) -->
    { Word @> 0x1000, Word @< 0x2000 }, !,
    { '$integer_and'(0xfff, Word, NNN) },
    [jump(NNN)].
decode(Word) -->
    { Word @> 0x2000, Word @< 0x3000 }, !,
    { '$integer_and'(0xfff, Word, NNN) },
    [call(NNN)].
decode(Word) -->
    { Word @> 0x6000, Word @< 0x7000 }, !,
    {   '$integer_and'(0xff, Word, NN),
        '$integer_shl'(2, Word, X0),
        '$integer_and'(0xf, X0, X)
    },
    [set(v(X),n(NN))].
decode(Word) -->
    { Word @> 0x7000, Word @< 0x8000 }, !,
    {   '$integer_and'(0xff, Word, NN),
        '$integer_shl'(2, Word, X0),
        '$integer_and'(0xf, X0, X)
    },
    [add(v(X),n(NN))].
decode(Word) -->
    { Word @> 0xa000, Word @< 0xb000 }, !,
    { '$integer_and'(0xfff, Word, NNN) },
    [set(i,n(NN))].
decode(Word) -->
    { Word @> 0xd000, Word @< 0xe000 }, !,
    {   '$integer_and'(0xf, Word, N),
        '$integer_shl'(1, Word, Y0),
        '$integer_and'(0xf, Y0, Y),
        '$integer_shl'(1, Y0, X0),
        '$integer_and'(0xf, X0, X)
    },
    [draw(X,Y,N)].
%decode(0x0nnn) --> [execute(NNN)].
%decode(0x00ee) --> [return].
%decode(0x2nnn) --> [execute_sub(NNN)].
%decode(0x3xnn) --> [skip_if_equal_reg_imm(Vx,NN)].
%decode(0x4xnn) --> [skip_if_diff_reg_imm(Vx,NN)].
%decode(0x5xy0) --> [skip_if_equal_reg_reg(Vx,Vy)].
%decode(0x6xnn) --> [store(Vx,NN)].
%decode(0x7xnn) --> [add(Vx,NN)].
%decode(0x8xy0) --> [store(Vx,Vy)].
%decode(0x8xy1) --> [or(Vx,Vy)].
%decode(0x8xy2) --> [and(Vx,Vy)].
%decode(0x8xy3) --> [xor(Vx,Vy)].
%decode(0x8xy4) --> [addf(Vx,Vy)].
%decode(0x8xy5) --> [subf(Vx,Vy)].
%decode(0x8xy6) --> [rshiftf(Vx,Vy)].
%decode(0x8xy7) --> [subff(Vx,Vy)].
%decode(0x8xye) --> [lshiftf(Vx,Vy)].
%decode(0x9xy0) --> [skip_diff(Vx,Vy)].
%decode(0xannn) --> [store(I,NNN)].
%decode(0xbnnn) --> [jump(NNN+V0)].
%decode(0xcxnn) --> [random(Vx,NN)].
%decode(0xdxyn) --> [sprite(Vx,Vy,N)].
%decode(0xex9e) --> [skip_key(Vx)].
%decode(0xexa1) --> [skip_not_key(Vx)].
%decode(0xfx07) --> [store_timer(Vx)].
%decode(0xfx0a) --> [wait_key(Vx)].
%decode(0xfx15) --> [set_timer(Vx)].
%decode(0xfx18) --> [set_sound_timer(Vx)].
%decode(0xfx1e) --> [add(I,Vx)].
%decode(0xfx29) --> [pointer(I,Vx)].
%decode(0xfx33) --> [bcd(I,Vx)].
%decode(0xfx55) --> [save(I)].
%decode(0xfx65) --> [restore(I)].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

load(delay(Z))      --> state(s(Z,_,_,_,_,_,_,_)).
load(sound(Z))      --> state(s(_,Z,_,_,_,_,_,_)).
load(registers(Z))  --> state(s(_,_,Z,_,_,_,_,_)).
load(stack(Z))      --> state(s(_,_,_,Z,_,_,_,_)).
load(counter(Z))    --> state(s(_,_,_,_,Z,_,_,_)).
load(code(Z))       --> state(s(_,_,_,_,_,Z,_,_)).
load(index(Z))      --> state(s(_,_,_,_,_,_,Z,_)).
load(memory(Z))     --> state(s(_,_,_,_,_,_,_,Z)).

store(delay(A))     --> state(s(_,B,C,D,E,F,G,H), s(A,B,C,D,E,F,G,H)).
store(sound(B))     --> state(s(A,_,C,D,E,F,G,H), s(A,B,C,D,E,F,G,H)).
store(registers(C)) --> state(s(A,B,_,D,E,F,G,H), s(A,B,C,D,E,F,G,H)).
store(stack(D))     --> state(s(A,B,C,_,E,F,G,H), s(A,B,C,D,E,F,G,H)).
store(counter(E))   --> state(s(A,B,C,D,_,F,G,H), s(A,B,C,D,E,F,G,H)).
store(code(F))      --> state(s(A,B,C,D,E,_,G,H), s(A,B,C,D,E,F,G,H)).
store(index(G))     --> state(s(A,B,C,D,E,F,_,H), s(A,B,C,D,E,F,G,H)).
store(memory(H))    --> state(s(A,B,C,D,E,F,G,_), s(A,B,C,D,E,F,G,H)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    CHIP-8.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

executor -->
    fetch(I), !,
    execute(I),
    executor.
executor --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    CHIP-8's Instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute(clear) -->
    { renderer(between(0,63), between(0,31), 0) }.
%execute(clear) -->
%    {   findall(
%            Row, (length(Row, 64), list_map(=(0), Row), between(1, 32, _)), Rows
%        )
%    },
%    store(screen(Rows)).
execute(jump(NNN)) -->
    store(pc(NNN)).
execute(call(NNN)) -->
    push(pc),
    store(pc(NNN)).
execute(return) -->
    pop(pc).
execute(draw(X,Y,N)) -->
    { renderer(=(X), =(Y), N) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Renderer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

renderer(G0_1, G1_1, N) :-
    call(G0_1, X),
    call(G1_1, Y),
    draw(X, Y, N),
    false.
renderer(_, _, _) :-
    render.

draw(X, Y, N) :-
    phrase_to_stream(draw(X, Y, N), user_output).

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
7.5 dup scale\n\
".

draw(X, Y, NN) -->
    "gsave\n",
    {   '$number_float'(NN, C0),
        ('$number_ddq'(C0, 256.0, C) ; '$halt'(1)), !,
        list_map(number_chars, [X,Y,C], [Xs,Ys,Cs])
    },
    map(identity, Xs), " ",
    map(identity, Ys), " ",
    "translate\n",
    map(identity, Cs), " ",
    "gsquare\n",
    % show,
    "grestore\n".

show --> "show\n".

cmd(Stream, G__0) :-
    phrase_to_stream(G__0, Stream),
    flush_stream(user_output).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(X) --> [X].

test :-
    false,
    phrase_to_stream(setup, user_output),
    Pixels = [
        draw(0,0,25),draw(1,1,0),draw(2,2,0),
        draw(63,0,0),draw(62,1,0),draw(61,2,0),
        draw(63,31,0),draw(62,30,0),draw(61,29,0),
        draw(0,31,0),draw(1,30,0),draw(2,29,0)
    ],
    list_map(cmd(user_output), Pixels),
    get_char(user_input, _).
test :-
    phrase_to_stream(setup, user_output),
    phrase(
        map(execute, [
            clear,
            draw(0,0,25),draw(1,1,127),draw(2,2,127),
            draw(63,0,127),draw(62,1,127),draw(61,2,127),
            draw(63,31,127),draw(62,30,127),draw(61,29,127),
            draw(0,31,127),draw(1,30,127),draw(2,29,127)
        ]),
        _,
        _
    ),
    get_char(user_input, _).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    $ ordines -t halt -l machine.pl -g test | gs -dNOPROMPT -g640x320 -r96 -q
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */
