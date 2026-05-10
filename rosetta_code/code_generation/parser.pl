:- module(parser, []).

/*
    stmt_list           =   {stmt} ;

    stmt                =   ';'
                          | Identifier '=' expr ';'
                          | 'while' paren_expr stmt
                          | 'if' paren_expr stmt ['else' stmt]
                          | 'print' '(' prt_list ')' ';'
                          | 'putc' paren_expr ';'
                          | '{' stmt_list '}'
                          ;

    paren_expr          =   '(' expr ')' ;

    prt_list            =   (string | expr) {',' (String | expr)} ;

    expr                =   and_expr            {'||' and_expr} ;
    and_expr            =   equality_expr       {'&&' equality_expr} ;
    equality_expr       =   relational_expr     [('==' | '!=') relational_expr] ;
    relational_expr     =   addition_expr       [('<' | '<=' | '>' | '>=') addition_expr] ;
    addition_expr       =   multiplication_expr {('+' | '-') multiplication_expr} ;
    multiplication_expr =   primary             {('*' | '/' | '%') primary } ;
    primary             =   Identifier
                          | Integer
                          | '(' expr ')'
                          | ('+' | '-' | '!') primary
                          ;
 */

:- use_module(library(debug)).
:- use_module(library(format)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
% :- use_module(library(charsio), [char_type/2]).
:- use_module(library(lists), [append/2, append/3, length/2, maplist/2, member/2]).

state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

rule(stmt(As), [stmt_list0(As), '}'], _). % End.
rule(stmt_list0(As), [stmt_list0(Ls), stmt(L)], _) :- % Merge.
    append(Ls, [stmt(L)], As). % Keep stmt.
rule(stmt_list0([A]), ['{', stmt(B)], _) :- % Create.
    A = stmt(B). % Keep stmt.

% Statement.
rule(stmt(;), [;], _).
rule(stmt(A), [id(B), =, expr(C), ;], _) :-
    A = (id(B) = expr(C)).
rule(stmt(A), [while0(B), stmt(C)], _) :-
    A = while(B, stmt(C)). % Keep stmt.
    % A = while(B, C).
rule(stmt(A), [if0(B), stmt(C), else, stmt(D)], _) :-
    dif(X, else),
    A = if(B, stmt(C), stmt(D)). % Keep stmt.
    % A = if(B, C, D).
rule(stmt(A), [if0(B), stmt(C)], X) :-
    dif(X, else),
    A = if(B, stmt(C)). % Keep stmt.
    % A = if(B, C).
rule(stmt(A), [prt_list(Bs), ;], _) :-
    A = print(Bs).
% rule(stmt(A), [print, '(', prt_list(B), ')', ;], _) :-
%     A = print(prt_list(B)).
rule(stmt(A), [putc0(B), ;], _) :-
    A = putc(B).

% While0.
rule(while0(A), [while, '(', expr(A), ')'], _).

% If0.
rule(if0(A), [if, '(', expr(A), ')'], _).

% Putc0.
rule(putc0(A), [putc, '(', expr(A), ')'], _).

% Prt List.
rule(prt_list0(As), [print, '(', B], _) :-
    member(B, [str(_), expr(_)]),
    As = [B].
rule(prt_list0(As), [prt_list0(Bs), ',', B], _) :-
    member(B, [str(_), expr(_)]),
    append(Bs, [B], As).
rule(prt_list(As), [prt_list0(As), ')'], _).

% Or.
rule(expr(A), [expr(B), or, and_expr(C)], _) :-
    A = or(B, C).
    % A = or(expr(B), and_expr(C)).
rule(expr(A), [and_expr(A)], X) :-
    % dif(X, or), % Wrong?
    dif(X, and).

% And.
rule(and_expr(A), [and_expr(B), and, equality_expr(C)], _) :-
    A = and(B, C).
    % A = and(and_expr(B), equality_expr(C)).
rule(and_expr(A), [equality_expr(A)], X) :-
    % dif(X, and), % Wrong?
    maplist(dif(X), [==, =\=]). % Wrong?

% Equality.
rule(equality_expr(A), [relational_expr(B), Op, relational_expr(C)], _) :-
    member(Op, [==, =\=]),
    A =.. [Op, B, C].
rule(equality_expr(A), [relational_expr(A)], X) :-
    maplist(dif(X), [==, =\=]), % Can be optional.
    maplist(dif(X), [<, =<, >, >=]).

% Relational.
rule(relational_expr(A), [addition_expr(B), Op, addition_expr(C)], _) :-
    member(Op, [<, =<, >, >=]),
    A =.. [Op, B, C].
rule(relational_expr(A), [addition_expr(A)], X) :-
    maplist(dif(X), [<, =<, >, >=]), % Can be optional.
    maplist(dif(X), [+, -]).

% Addition.
rule(addition_expr(A), [addition_expr(B), Op, multiplication_expr(C)], X) :-
    maplist(dif(X), [*, /, mod]),
    member(Op, [+, -]),
    A =.. [Op, B, C].
rule(addition_expr(A), [multiplication_expr(A)], X) :-
    maplist(dif(X), [*, /, mod]).

% Multiplication.
rule(multiplication_expr(A), [multiplication_expr(B), Op, primary(C)], _) :-
    member(Op, [*, /, mod]),
    A =.. [Op, B, C].
rule(multiplication_expr(A), [primary(A)], _).

rule(multiplication_expr(A), [Op, multiplication_expr(B)], X) :-
    maplist(dif(X), [*, /, mod]),
    member(Op, [+, -]),
    (   Op = (-) ->
        A = -B
    ;   A = B
    ).
/*
rule(multiplication_expr(A), [B, Op, multiplication_expr(C)], X) :-
    member(Op, [+, -]),
    B \= addition_expr(_), % Force reduction if B isn't an addition_expr.
    (   Op = (-) ->
        A = -C
    ;   A = C
    ).
% */

% Primary.
rule(primary(A), [id(B)], X) :-
    dif(X, =),
    A = id(B).
rule(primary(A), [int(B)], _) :-
    A = int(B).
rule(primary(A), ['(', expr(A), ')'], _).

% TODO: How to fix this? Move it higher?
% Source: https://stackoverflow.com/questions/53607313/how-to-deal-with-unary-minus-and-exponentiation-in-an-expression-parser
% rule(primary(A), [+, primary(B)], _) :-
%     A = +primary(B).
% rule(primary(A), [-, primary(B)], _) :-
%     A = -primary(B).
rule(primary(A), [not, primary(B)], _) :-
    A = not(B).


print_seq([A|As], S) :-
    (   A = str(_) ->
        B = prts(A, ;)
    ;   A = expr(C) ->
        B = prti(C, ;)
    ),
    S0 = seq(;, B),
    print_seq_(As, S0, S).
print_seq_([], S, S).
print_seq_([A|As], S0, S) :-
    (   A = str(_) ->
        B = prts(A, ;)
    ;   A = expr(C) ->
        B = prti(C, ;)
    ),
    % S1 = seq(S0, seq(;, B)),
    S1 = seq(S0, B),
    print_seq_(As, S1, S).

% Sequence.
rule2(seq(A, B), [A, C, ;], _) :- % Merge.
    A = seq(_, _),
    % member(B, [=(_, _)]).
    member(C, [=(_, _), prtc(_, _), print(_)]),
    write([seq, merge, [A, C]]), nl,
    (   C = print(B) ->
        true
    ;   B = C
    ).
rule2(seq(A, B), [A, B], X) :- % Merge.
    A = seq(_, _),
    member(B, [if(_, _), while(_, _), ;]),
    write([seq, merge2, [A, B]]), nl,
    (   B = if(_, _) ->
        dif(X, else)
    ;   true
    ).
rule2(seq(;, A), [B, ;], _) :- % Create.
    member(B, [=(_, _), prtc(_, _), print(_)]),
    % write([print_here, B]), nl,
    (   B = print(B0) ->
        A = B0
    ;   A = B
    ).
    % $ (   B = print(B0) ->
    %     B0 = seq(;, A)
    % ;   A = B
    % ).
rule2(seq(;, A), [A], X) :- % Create.
    member(A, [if(_, _), while(_, _), ;]),
    (   B = if(_, _) ->
        dif(X, else)
    ;   true
    ).
rule2(seq(A, B), [C, D, E], _) :- % List. Merge.
    C = '{',
    D = seq(A, B),
    E = '}'.
% rule2(seq(A, B), [C, D, E], _) :- % List.
%     C = '{',
%     member(D, [if(_, _), while(_, _), ;, seq(_, _)]),
%     E = '}',
%     (   D = seq(A, B) ->
%         true
%     ;   A = D, throw(unexpected_path)
%     ).
rule2(seq(A, B), [A, C], _) :- % Merge.
    A = seq(_, _),
    C = seq(_, _),
    (   *false, C = seq(;, B) ->
        nl, write(here), nl,
        true
    ;   B = C
    ),
    write('succeeded -->'), nl.

% If.
rule2(if(A), [B, C, D, E], _) :- % Begin.
    B = if,
    C = '(',
    D = expr(A),
    E = ')'.
rule2(if(A, B), [C, D], X) :- % First end.
    % dif(X, else),
    C = if(A),
    D = seq(_, _),
    B = if(D, ;).
rule2(if(A, B), [C, D, E], X) :- % Second end.
    C = if(A, if(C0, ;)),
    D = else,
    E = seq(_, _),
    (   E = seq(;, E0), E0 = if(_, _) ->
        B = if(C0, E0)
    ;   B = if(C0, E)
    ).

% While.
rule2(while(A), [B, C, D, E], _) :-
    B = while,
    C = '(',
    D = expr(A),
    E = ')'.
rule2(while(A, B), [C, D], X) :-
    C = while(A),
    D = seq(_, _),
    B = D.

% Assign.
rule2(=(A, B), [C, =, D], _) :-
    C = id(_),
    D = expr(B),
    A = C.

% Print.
rule2(prt_list0(As), [B, C, D], _) :-
    B = print,
    C = '(',
    member(D, [str(_), expr(_)]),
    As = [D].
rule2(prt_list0(As), [B, C, D], _) :-
    B = prt_list0(Bs),
    C = (','),
    member(D, [str(_), expr(_)]),
    append(Bs, [D], As).
% rule2(seq(A, B), [A, prt_list0(As), ')', ;], _) :-
%     % merge rule.
%     A = seq(_, _),
%     print_seq(As, B).
rule2(print(A), [prt_list0(As), ')'], _) :-
    print_seq(As, seq(;, A)).
    % print_seq(As, A).
% rule2(print(As), [prt_list0(As), ')'], _).

% Putc.
rule2(prtc(A, ;), [B, C, D, E], _) :-
    B = putc,
    C = '(',
    D = expr(A),
    E = ')'.

% Expression.
rule2(expr(A), [B, C, D], X) :-
    dif(X, and),
    B = expr(B0),
    C = or,
    D = and_expr(D0),
    A =.. [C, B0, D0].
rule2(expr(A), [B], X) :-
    dif(X, and),
    B = and_expr(A).

% And.
rule2(and_expr(A), [B, C, D], X) :-
    maplist(dif(X), [==, =\=]),
    B = and_expr(B0),
    C = and,
    D = equality_expr(D0),
    A =.. [C, B0, D0].
rule2(and_expr(A), [B], X) :-
    maplist(dif(X), [==, =\=]),
    B = equality_expr(A).

% Equality.
rule2(equality_expr(A), [B, C, D], X) :-
    maplist(dif(X), [<, =<, >, >=]),
    B = relational_expr(B0),
    member(C, [==, =\=]),
    D = relational_expr(D0),
    A =.. [C, B0, D0].
rule2(equality_expr(A), [B], X) :-
    maplist(dif(X), [<, =<, >, >=]),
    maplist(dif(X), [==, =\=]),
    B = relational_expr(A).

% Relational.
rule2(relational_expr(A), [B, C, D], X) :-
    maplist(dif(X), [+, -]),
    B = addition_expr(B0),
    member(C, [<, =<, >, >=]),
    D = addition_expr(D0),
    A =.. [C, B0, D0].
rule2(relational_expr(A), [B], X) :-
    maplist(dif(X), [+, -]),
    maplist(dif(X), [<, =<, >, >=]),
    B = addition_expr(A).

% Addition.
rule2(addition_expr(A), [B, C, D], X) :-
    maplist(dif(X), [*, /, mod]),
    B = addition_expr(B0),
    member(C, [+, -]),
    D = multiplication_expr(D0),
    A =.. [C, B0, D0].
rule2(addition_expr(A), [B], X) :-
    maplist(dif(X), [*, /, mod]),
    B = multiplication_expr(A).

% Multiplication.
rule2(multiplication_expr(A), [B, C, D], _) :-
    B = multiplication_expr(B0),
    member(C, [*, /, mod]),
    D = primary(D0),
    A =.. [C, B0, D0].
rule2(multiplication_expr(A), [B], _) :-
    B = primary(A).
rule2(multiplication_expr(A), [B, C], X) :-
    maplist(dif(X), [*, /, mod]),
    member(B, [+, -]),
    C = multiplication_expr(C0),
    (   B = (-) ->
        A =.. [neg, C0, ;]
    ;   A = C0
    ).

% Primary.
rule2(primary(A), [B, C, D], _) :-
    B = '(',
    C = expr(A),
    D = ')'.
rule2(primary(A), [A], X) :-
    (   A = id(_), dif(X, =)
    ;   A = int(_)
    ).
rule2(primary(A), [B, C], X) :-
    B = not,
    C = primary(C0),
    A = not(C0, ;).

parse(Ts, Ast) :-
    phrase(parser, [s([], Ts)], [s(Ast, [])]).

parser --> reduce, !, parser.
parser --> shift, !, parser.
parser --> accept.

reduce --> state(S0, S),
    {   s(Stack0, Ts) = S0,
        append(Ts0, Ts1, Stack0),
        (   Ts = [] ->
            true
        ;   Ts = [T0|_] % Look ahead.
        ),
        rule(T, Ts1, T0),
        % rule2(T, Ts1, T0), % Rule2 isn't perfect, doing it in one go is bad.
        append(Ts0, [T], Stack),
        % format("reduce: ~q\n", [S]),
        S = s(Stack, Ts)
    }.

shift --> state(S0, S),
    {   s(Stack0, [T|Ts]) = S0,
        append(Stack0, [T], Stack),
        % format("shift: ~q\n", [S]),
        S = s(Stack, Ts)
    }.


accept --> state(s(Ls, [])),
    {   (   member(L, Ls), L \= stmt(_) ->
            writeq([L, Ls]), nl,
            throw(syntax_error(L, Ls))
        ;   true
        )
    }.
% accept --> state(s(_, [])). % rule2 version.

printer(seq(_, _), 'Sequence').
printer(=(_, _), 'Assign').
printer(id(_), 'Identifier').
printer(int(_), 'Integer').
printer(str(_), 'String').
% Operatator.
printer(+(_, _), 'Add').
printer(*(_, _), 'Multiply').
printer(/(_, _), 'Divide').
printer(mod(_, _), 'Mod').
printer(-(_, A), 'Subtract') :- dif(A, ;).
printer(sub(_, _), 'Subtract').
printer(<(_, _), 'Less').
printer(=<(_, _), 'LessEqual').
printer(>(_, _), 'Greater').
printer(>=(_, _), 'GreaterEqual').
printer(==(_, _), 'Equal').
printer(=\=(_, _), 'NotEqual').
printer(and(_, _), 'And').
printer(or(_, _), 'Or').
printer(-(_, ;), 'Negate').
printer(neg(_, ;), 'Negate').
printer(not(_, ;), 'Not').
% Control.
printer(if(_, _), 'If').
printer(while(_, _), 'While').
% Print.
printer(prti(_, _), 'Prti').
printer(prts(_, _), 'Prts').
% Putc.
printer(prtc(_, _), 'Prtc').
