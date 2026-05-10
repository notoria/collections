:- library("dcg").
:- library("list").
:- library("pio").
:- library("format").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Machine
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

vm(s(0,[])).

run(Is, S0, S) :-
    list_foldl(execute, Is, S0, S).

debug(I, S0, S) :-
    execute(I, S0, S),
    portray_clause(user_error, [I,S0,S]).

execute(+, s(M,Mem0), s(M,[M-V|Mem])) :-
    list_select(M-V0, Mem0, Mem), !,
    '$integer_add'(1, V0, V).
execute(+, s(M,Mem), s(M,[M-1|Mem])).
execute(-, s(M,Mem0), s(M,[M-V|Mem])) :-
    list_select(M-V0, Mem0, Mem), !,
    '$integer_add'(-1, V0, V).
execute(-, s(M,Mem), s(M,[M- -1|Mem])).
execute(>, s(M0,Mem), s(M,Mem)) :-
    '$integer_add'(1, M0, M).
execute(<, s(M0,Mem), s(M,Mem)) :-
    '$integer_add'(-1, M0, M).
execute([I|Is], S0, S) :-
    arg(1, S0, M),
    arg(2, S0, Mem),
    list_element(Mem, M-V), V @\= 0, !,
    run([I|Is], S0, S1),
    % list_foldl(execute, [I|Is], S0, S1),
    execute([I|Is], S1, S).
execute([_|_], S, S).
execute('.', S, S) :-
    arg(1, S, M),
    arg(2, S, Mem),
    list_element(Mem, M-V), !,
    char_code(C, V),
    put_char(user_output, C).
execute('.', S, S) :-
    char_code(C, 0),
    % put_char(user_output, C).
    true.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Parser
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

parser(Cs0, _Is) :-
    \+ ground(Cs0), !,
    throw(error(instantiation_error,parser/2)).
parser(Cs0, Is) :-
    phrase(bf_lazy(clean, Cs0), Cs),
    phrase(bf_lazy(instruction, Is), Cs), !.

clean(C) --> { list_map(@\=(C), "+-<>.,[]") }, !.
clean(C) --> [C].

instruction(I) --> [I], { list_element("+-<>.,", I) }.
instruction(I) --> "[", bf_lazy(instruction, I), "]".

bf_lazy(_G__1, []) --> [].
bf_lazy(G__1, [E|Es]) --> call(G__1, E), bf_lazy(G__1, Es).

bf_any(E) --> [E].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").

test :-
    Is = [+,[>,+,<,-]],
    vm(S0),
    run(Is, S0, S),
    portray_clause(user_output, [S0,S]).

hello :-
    % Hello World!
    Cs = "++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.",
    % Is= [
    %     +,+,+,+,+,+,+,+,[>,+,+,+,+,[>,+,+,>,+,+,+,>,+,+,+,>,+,<,<,<,<,-],>,+,
    %     >,+,>,-,>,>,+,[<],<,-],>,>,.,>,-,-,-,.,+,+,+,+,+,+,+,.,.,+,+,+,.,>,>,
    %     .,<,-,.,<,.,+,+,+,.,-,-,-,-,-,-,.,-,-,-,-,-,-,-,-,.,>,>,+,.,>,+,+,'.'
    % ],
    parser(Cs, Is),
    vm(S0),
    nl,
    run(Is, S0, S),
    nl,
    portray_clause(user_output, [S0,S]).

mandelbrot :-
    phrase_from_file(bf_lazy(bf_any, Cs), [type(text)], "mandelbrot.bf"), !,
    parser(Cs, Is),
    vm(S0),
    nl,
    run(Is, S0, S),
    nl,
    portray_clause(user_output, [S0,S]).
