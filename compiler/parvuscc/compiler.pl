:- library("dcg").
:- include("lexer").
:- include("parser").
:- include("assembler").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

all(G__1, []) --> [].
all(G__1, [E|Es]) --> call(G__1, E), all(G__1, Es).

foldl(G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

identity(X) --> [X].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Output.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

output(Is) :-
    \+ ground(Is), !,
    throw(error(instantiation_error,output/1)).
output(Is) :-
    phrase(output(Is), Cs),
    all('$write_atomic'(user_output), Cs).

output(Is) -->
    "   .global main\n",
    "main:\n",
    all(output_instruction, Is),
    "   ret\n".

% output_instruction(I) -->
%     { inspector(I), false }.
output_instruction(mov(V0,V)) -->
    "   ", "mov", output_value(V0), ",", output_value(V), "\n".

output_value($(N)) -->
    " ", { number_chars(N, Cs) }, "$", all(identity, Cs).
output_value('%'(A)) -->
    " ", { atom_chars(A, Cs) }, "%", all(identity, Cs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compiler.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

compiler :-
    arguments([Cs0|_]),
    % inspector(Cs0),
    tokenizer(Cs0, Ts),
    % inspector(Ts),
    parser(Ts, A),
    % inspector(A),
    assembler(A, Is),
    % inspector(Is),
    output(Is),
    halt(0).
compiler :-
    halt(1).

arguments(As) :-
    '$args'(As0),
    append(_, ["--"|As], As0), !.

inspector(T) :-
    write_to_stream(user_error, [ops(true)], T), nl(user_error).
