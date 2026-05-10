:- library("dcg").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Assembler.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

assembler(A, Is) :-
    \+ ground(A), !,
    throw(error(instantiation_error,assembler/2)).
assembler(A, Is) :-
    phrase(asm_expression(A), Is).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Expression.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

asm_expression($(N)) -->
    [mov($(N),'%'(rax))].
