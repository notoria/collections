:- module(cg, []).

:- use_module(library(debug)).
:- use_module(library(format)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(lists), [
    append/2,
    append/3,
    length/2,
    maplist/2,
    maplist/3,
    member/2,
    nth0/3
]).

state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

% :- meta_predicate tree_walker(2, ?, ?, ?).
tree_walker(_, [], Ls, Ls).
tree_walker(G, [S0|Ss], Ls0, Ls) :-
    (   call(G, S0, Ls1) ->
        append(Ls0, Ls1, Ls2)
    ;   Ls2 = Ls0
    ),
    S0 =.. [_|Args],
    tree_walker(G, Args, Ls2, Ls3),
    tree_walker(G, Ss, Ls3, Ls).

compile([], [], _Ids, _Strs).
compile([stmt(S)|Ss], Is, Ids, Strs) :-
    (   var(S) ->
        throw(error(instantiation_error, compile/4))
    ;   true
    ),
    (   S = (id(Id)=expr(E)) ->
        nth0(N, Ids, Id),
        compile_expr(Ids, E, Is1),
        % append([Is1, [store(N)], Is0], Is)
        append([Is1, [store(N)]], Is2),
        append(Is2, Is0, Is)
    ;   S = print(Ls) ->
        compile_print(Ids, Strs, Ls, Is1),
        append(Is1, Is0, Is)
    ;   S = putc(E) ->
        compile_expr(Ids, E, Is1),
        append([Is1, [prtc]], Is2),
        append(Is2, Is0, Is)
    ;   S = if(A, B) ->
        compile_expr(Ids, A, Is1),
        compile([B], Is2, Ids, Strs),
        length(Is2, N),
        % append([Is1, [jz(N)], Is2, Is0], Is)
        append([Is1, [jz(N)], Is2], Is3),
        append(Is3, Is0, Is)
    ;   S = if(A, B, C) ->
        compile_expr(Ids, A, Is1),
        compile([B], Is2, Ids, Strs),
        compile([C], Is3, Ids, Strs),
        length(Is2, N2),
        Nz is N2 + 1,
        length(Is3, N3),
        % append([Is1, [jz(Nz)], Is2, [jmp(N3)], Is3, Is0], Is)
        append([Is1, [jz(Nz)], Is2, [jmp(N3)], Is3], Is4),
        append(Is4, Is0, Is)
    ;   S = while(A, B) ->
        compile_expr(Ids, A, Is1),
        compile([B], Is2, Ids, Strs),
        length(Is1, N1),
        length(Is2, N2),
        Nz is N2 + 1,
        N is -(N1 + 1 + N2),
        % append([Is1, [jz(Nz)], Is2, [jmp(N)], Is0], Is)
        append([Is1, [jz(Nz)], Is2, [jmp(N)]], Is3),
        append(Is3, Is0, Is)
    ;   S = [_|_] ->
        compile(S, Is1, Ids, Strs),
        append(Is1, Is0, Is)
    ;   throw(todo(S))
    ),
    compile(Ss, Is0, Ids, Strs).

compile_print(_, _, [], []).
compile_print(Ids, Ss, [L|Ls], Is) :-
    (   L = expr(E) ->
        compile_expr(Ids, E, Is1),
        append([Is1, [prti], Is0], Is)
    ;   L = str(S) ->
        nth0(N, Ss, S),
        append([push(N), prts], Is0, Is)
    ;   throw(unknown_in_print(L, Ls))
    ),
    compile_print(Ids, Ss, Ls, Is0).

compile_putc(putc(int(I)), [push(I), prtc]).

compile_expr(Ids, E, Is) :-
    (   E = id(Id) ->
        nth0(N, Ids, Id),
        Is = [fetch(N)]
    ;   E = int(I) ->
        Is = [push(I)]
    ;   E =.. [Op0|Args],
        length(Args, N),
        maplist(compile_expr(Ids), Args, Iss),
        (   asm_op(Op0/N, Op) ->
            true
        ;   throw(unknown_operator(Op0/N))
        ),
        append(Iss, Is1),
        append(Is1, [Op], Is)
    ).

asm_op((+)/2, add).
asm_op((-)/2, sub).
asm_op((*)/2, mul).
asm_op((/)/2, div).
asm_op((mod)/2, mod).
asm_op((<)/2, lt).
asm_op((>)/2, gt).
asm_op((=<)/2, le).
asm_op((>=)/2, ge).
asm_op((==)/2, eq).
asm_op((=\=)/2, ne).
asm_op((and)/2, and).
asm_op((or)/2, or).
asm_op((-)/1, neg).
asm_op((not)/1, not).

% compile(NIds, NStr) --> state(s([], _)).
% compile(NIds, NStr) --> state(S0, S),
%     {   s([stmt(T)|Ss]) = S0,
%         S = s([stmt(T)|Ss]),
%     }.
