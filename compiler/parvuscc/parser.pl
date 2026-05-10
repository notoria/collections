:- library("dcg").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Parser.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

parser(Ts, A) :-
    \+ ground(Ts), !,
    throw(error(instantiation_error,parser/2)).
parser(Ts, A) :-
    phrase(expr(A), Ts), !.

/*
    expr = primary
    primary = "(" expr ")" | num
*/

expr(A) --> primary(A).

primary(A)    --> [token(graphic,"(")], expr(A), [token(graphic,")")].
primary($(N)) --> [token(numeric,Cs)], { number_chars(N, Cs) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Consumer.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

parser_eager(G__1, [A|As]) --> call(G__1, A), parser_eager(G__1, As).
parser_eager(G__1, [])     --> [].

parser_lazy(G__1, [])     --> [].
parser_lazy(G__1, [A|As]) --> call(G__1, A), parser_lazy(G__1, As).
