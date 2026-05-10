:- library("dcg").


% Type issue:
% TODO: without type first.

parser(Ts, Fs) :-
    \+ ground(Ts), !,
    throw(error(instantiation_error,parser/2)).
parser(Ts, Fs) :-
    phrase(program(Fs), Ts).

program(Fs) -->
    parser_lazy(function, Fs).

function(function(Name,Args,Stmts)) -->
    [token(keyword,"fn")], [token(identifier,Name)],
    [token(graphic,"(")], arguments(Args), [token(graphic,")")],
    statement(block(Stmts)).

arguments([]) --> [].
arguments([variable(Arg)|Args]) -->
    [token(identifier,Arg)], arguments_(Args).

arguments_([]) --> [].
arguments_([Arg|Args]) -->
    [token(graphic,",")], [token(identifier,Arg)], arguments_(Args).

% last_expression('()'([])) --> [].
% last_expression(E) --> expression(E).

last_expression([], '()') --> [].
last_expression([E0|Es], E) --> foldl('@last_expression', Es, E0, E).

'@last_expression'(E1, E0, E) --> [E0], { E = E1 }.

statement(block(Stmts)) -->
    [token(graphic,"{")],
    parser_lazy(statement, Stmts),
    [token(graphic,"}")].
    % parser_lazy(expression, Es).
    % { phrase(last_expression(Es0, E), Es) }.
% statement(expression(Stmts,Expr)) -->
%     [token(graphic,"{")],
%     parser_lazy(statement, Stmts),
%     expression(Expr),
%     [token(graphic,"}")].
statement(return(E)) -->
    [token(keyword,"return")],
    expression(E),
    [token(graphic,";")].
statement(loop(Stmts)) -->
    [token(keyword,"loop")],
    statement(block(Stmts)).
statement(break) -->
    [token(keyword,"break")],
    [token(graphic,";")].
statement(continue) -->
    [token(keyword,"continue")],
    [token(graphic,";")].
statement(variable(V)=E) -->
    [token(identifier,V)],
    [token(graphic,"=")],
    expression(E),
    [token(graphic,";")].
statement(expression(E)) -->
    expression(E),
    [token(graphic,";")].
% statement(condition(Expr,Then,Else)) -->
%     expression(condition(Expr,Then,Else)).

% expression(condition(Expr,Then,Else)) -->
%     [token(keyword,"if")],
%     expression(Expr),
%     statement(block(Then)),
%     [token(keyword,"else")],
%     statement(block(Else)).
expression(match(Expr,VEs)) -->
    [token(keyword,"match")],
    [token(graphic,"{")],
    parser_lazy(value_expression, VEs),
    [token(graphic,"}")].
expression(E) -->
    relation(E).

value_expression(=>(Value,Expr)) -->
    value(Value), [token(graphic,"=>")], expression(Expr).

relation_(==)  --> [token(graphic,"==")].
relation_(\==) --> [token(graphic,"!=")].
relation_(=<)  --> [token(graphic,"=<")].
relation_(>=)  --> [token(graphic,">=")].
relation_(<)   --> [token(graphic,"<")].
relation_(>)   --> [token(graphic,">")].

relation(R) -->
    binary_expression(sum, E0), relation_(A), binary_expression(sum, E),
    { R =.. [A,E0,E] }.
relation(E) --> binary_expression(sum, E).

binary_operator(sum, +)     --> [token(graphic,"+")].
binary_operator(sum, -)     --> [token(graphic,"-")].
binary_operator(product, *) --> [token(graphic,"*")].
binary_operator(product, /) --> [token(graphic,"/")].

binary_expression(sum, E) -->
    binary_expression(product, E0),
    binary_operator(sum, A),
    binary_expression(sum, E1),
    { E =.. [A,E0,E1] }.
binary_expression(sum, E) --> binary_expression(product, E).
binary_expression(product, E) -->
    unary_expression(E0),
    binary_operator(product, A),
    binary_expression(product, E1),
    { E =.. [A,E0,E1] }.
binary_expression(product, E) --> unary_expression(E).

unary_operator(+) --> [token(graphic,"+")].
unary_operator(-) --> [token(graphic,"-")].
unary_operator(&) --> [token(graphic,"&")].

unary_expression(E) -->
    unary_operator(A), unary_expression(E0),
    { E =.. [A,E0] }.
unary_expression(E) --> primary(E).

primary(E) --> [token(graphic,"(")], expression(none, E), [token(graphic,")")].
primary(variable(Name)) --> [token(identifier,Name)].
primary(number(N)) --> [token(number,N)].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

parser_lazy(G__1, []) --> [].
parser_lazy(G__1, [E|Es]) --> call(G__1, E), parser_lazy(G__1, Es).

parser_eager(G__1, [E|Es]) --> call(G__1, E), parser_eager(G__1, Es).
parser_eager(G__1, []) --> [].

parser_any(E) --> [E].
