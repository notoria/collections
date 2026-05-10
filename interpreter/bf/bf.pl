:- library("dcg").
:- library("list").
:- library("pio").
:- library("format").
:- flag(occurs_check, false).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Machine
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

vm(s(Zs,0,Zs)) :-
    Zs = [0|Zs].

run(Is, S0, S) :-
    list_foldl(execute, Is, S0, S).

debug(I, S0, S) :-
    execute(I, S0, S),
    portray_clause(user_error, [I,S0,S]).

execute(+, s(Ls,N0,Rs), s(Ls,N,Rs)) :-
    '$integer_add'(1, N0, N).
    % '$integer_and'(0xff, N1, N).
execute(-, s(Ls,N0,Rs), s(Ls,N,Rs)) :-
    '$integer_add'(1, N, N0).
    % '$integer_and'(0xff, N1, N).
execute(>, s(Ls,N0,[N|Rs]), s([N0|Ls],N,Rs)).
execute(<, s([N|Ls],N0,Rs), s(Ls,N,[N0|Rs])).
execute([I|Is], S0, S) :-
    '$term_arg0'(get, 1, S0, N),
    N @\= 0, !,
    run([I|Is], S0, S1),
    % list_foldl(execute, [I|Is], S0, S1),
    execute([I|Is], S1, S).
execute([_|_], S, S).
execute('.', S, S) :-
    stream_property(So, alias(user_output)),
    '$term_arg0'(get, 1, S, N),
    '$char_code'(C, N),
    '$stream_put'(char, So, C),
    '$stream_flush'(So).
    % put_char(user_output, C).
execute(',', s(Ls,_,Rs), s(Ls,N,Rs)) :-
    stream_property(Si, alias(user_input)),
    '$stream_get'(char, Si, C),
    '$char_code'(C, N).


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
