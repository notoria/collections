:- module(tree_walk, []).

:- use_module(library(debug)).
:- use_module(library(format)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
% :- use_module(library(charsio), [char_type/2]).
:- use_module(library(lists), [append/2, append/3, length/2, maplist/2, member/2]).

state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

% End.
execute([]) --> state(_).

% Statements.
execute([stmt([S|Ss0])|Ss]) -->
    execute([S|Ss0]),
    execute(Ss).

% No operation.
execute([stmt(;)|Ss]) -->
    execute(Ss).

% Print.
execute([stmt(print(Ls))|Ss]) --> state(s(Mem), s(Mem)),
    { maplist(print(Mem), Ls) },
    execute(Ss).

% Putc.
execute([stmt(putc(E))|Ss]) --> state(s(Mem), s(Mem)),
    {   eval(Mem, E, R),
        char_code(C, R),
        write(C)
    },
    execute(Ss).

% Assignment.
execute([stmt(id(Id) = expr(E))|Ss]) --> state(s(Mem0), s(Mem)),
    {   eval(Mem0, E, R),
        (   select(id(Id)-_, Mem0, Mem1) ->
            Mem = [id(Id)-R|Mem1]
        ;   Mem = [id(Id)-R|Mem0]
        )
    },
    execute(Ss).

% If.
execute([stmt(if(E, A, B))|Ss]) --> state(s(Mem0)),
    % { format("~q\n", [[stmt(if(E, A, B))|Ss]]) },
    {   eval(Mem0, E, R),
        (   R =\= 0 ->
            S = A
        ;   S = B
        )
    },
    execute([S|Ss]).
execute([stmt(if(E, A))|Ss]) --> state(s(Mem0)),
    {   eval(Mem0, E, R),
        (   R =\= 0 ->
            S = A
        ;   S = stmt(;)
        )
    },
    execute([S|Ss]).

% While.
execute([stmt(while(E, S))|Ss0]) --> state(s(Mem0)),
    % { format("~q\n", [[stmt(while(E, S))|Ss0]]) },
    {   eval(Mem0, E, R),
        (   R =\= 0 ->
            Ss = [S, stmt(while(E, S))|Ss0]
        ;   Ss = Ss0
        )
    },
    execute(Ss).

% Error.
execute([stmt(Unknown)|Ss]) --> state(_),
    { throw(unknown_statement(Unknown)) }.

% Evaluation expressions.
eval(Mem, id(Id), E) :-
    (   member(id(Id)-E, Mem) ->
        true
    ;   throw(read_uninitialised_variable(Id)) % Or return 0.
    ;   E = 0
    ).
eval(_Mem, int(E), E).
% Arithmetic: Binary.
eval(Mem, A0+B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    E is A + B.
eval(Mem, A0-B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    E is A - B.
eval(Mem, A0*B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    E is A * B.
eval(Mem, A0/B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    E is A // B.
eval(Mem, A0 mod B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    E is A mod B.
% Arithmetic: Unary.
eval(Mem, -A0, E) :-
    eval(Mem, A0, A),
    E is -A.
% Boolean operators: Binary.
eval(Mem, A0 < B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    (   A < B ->
        E = 1
    ;   E = 0
    ).
eval(Mem, A0 =< B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    (   A =< B ->
        E = 1
    ;   E = 0
    ).
eval(Mem, A0 > B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    (   A > B ->
        E = 1
    ;   E = 0
    ).
eval(Mem, A0 >= B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    (   A >= B ->
        E = 1
    ;   E = 0
    ).
eval(Mem, A0 == B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    (   A == B ->
        E = 1
    ;   E = 0
    ).
eval(Mem, A0 =\= B0, E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    (   A =\= B ->
        E = 1
    ;   E = 0
    ).
eval(Mem, and(A0, B0), E) :-
    eval(Mem, A0, A),
    eval(Mem, B0, B),
    (   A =\= 0, B =\= 0 ->
        E = 1
    ;   E = 0
    ).
eval(Mem, or(A0, B0), E) :-
    (   eval(Mem, A0, A), A =\= 0 ->
        E = 1
    ;   eval(Mem, B0, B), B =\= 0 ->
        E = 1
    ;   E = 0
    ).
% Boolean operators: Unary.
eval(Mem, not(A0), E) :-
    eval(Mem, A0, A),
    (   A =\= 0 ->
        E = 0
    ;   E = 1
    ).





print(Mem, expr(E)) :-
    eval(Mem, E, R),
    write(R).
print(_Mem, str(Str)) :-
    % maplist(write, Str).
    phrase(print_, Str).

print_ --> [].
print_ -->
    [C0],
    (   { C0 \= (\) } ->
        { write(C0) }
    ;   [C1],
        (   { C1 = n } ->
            { write('\n') }
        ;   { C1 = (\) } ->
            { write('\\') }
        ;   { false }
        )
    ),
    print_.
