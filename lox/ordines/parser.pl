:- library("dcg").
:- library("list").
:- include("lexer").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    AST.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

program --> declarations.

% Declarations.
declarations --> [].
declarations --> declaration, declarations.

declaration --> class.
declaration --> fun.
declaration --> var.
declaration --> statement.

class --> [class,id(_)], ("<", [id(_)], ! '|' []), "{", functions, "}".

fun --> [fun], function.
var --> [var,id(_)], ("=", expression, ! '|' []), [;].

% Statements.
statement --> expr.
statement --> for.
statement --> if.
statement --> print.
statement --> return.
statement --> while.
statement --> block.

expr --> expression, [;].

for -->
    [for], "(",
    (var '|' expr '|' [;]), !,
    (expression '|' []), !, [;],
    (expression '|' []), !,
    ")", statement.

if --> [if], "(", expression, ")", statement, else.

else --> [else], !, statement.
else --> [].

print --> [print], expression, [;].

return --> [return], (expression '|' []), !, [;].

while --> [while], "(", expression, ")", statement.

block --> "{", declarations, "}".

% Expressions.
expression --> assignment.

% assignment --> call_, [=], !, assignment. % Hack for "super.a = a;".
assignment --> (call_, "." '|' []), [id(_)], "=", !, assignment.
assignment --> or.

or --> and, or_s.
or_s --> [or], !, and, or_s.
or_s --> [].

and --> equality, and_s.
and_s --> [and], !, equality, and_s.
and_s --> [].

equality --> comparison, equalities.
equalities --> [O], { list_element([\=,==], O) }, !, comparison, equalities.
equalities --> [].

comparison --> term, comparisons.
comparisons --> [O], { list_element([>,>=,<,=<], O) }, !, term, comparisons.
comparisons --> [].

term --> factor, terms.
terms --> [O], { list_element([-,+], O) }, !, factor, terms.
terms --> [].

factor --> unary, factors.
factors --> [O], { list_element([/,*], O) }, !, unary.
factors --> [].

unary --> [O], { list_element([\+,-], O) }, !, unary.
unary --> call_.

call_ --> primary, calls.
calls --> "(", arguments, ")", calls.
calls --> ".", [id(_)], calls.
calls --> [].

primary -->
    [T], { list_element([number(_),string(_),id(_),true,false,nil,this], T) }.
primary --> "(", expression, ")".
primary --> [super, '.', id(_)].

% Utility rules.
functions --> function, !, functions.
functions --> [].

function --> [id(_)], "(", parameters, ")", block.

parameters --> [id(_)], !, parameters_.
parameters --> [].
parameters_ --> ",", !, [id(_)], parameters_.
parameters_ --> [].

arguments --> expression, !, arguments_.
arguments --> [].
arguments_ --> ",", !, expression, arguments_.
arguments_ --> [].
