:- library("dcg").
:- library("list").
:- library("fold").
:- library("format").
:- library("log").
:- flag(occurs_check, false).
:- op(975,  fx, *). *(_). goal_expansion(*_, true).


map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

bindings0([]).
bindings0([A|As]) :-
    list_split(As, Bs, Cs),
    % list_map(dif(A), Bs),
    list_map(=(A), Cs),
    bindings0(Bs).

'@bindings1'([], _Ws).
'@bindings1'([V|Vs], Ws0) :-
    list_select(V, Ws0, Ws),
    '@bindings1'(Vs, Ws).
'@bindings1'([_|Vs], Ws) :-
    '@bindings1'(Vs, Ws).

bindings1([]).
bindings1([Vs|Vss]) :-
    '$unique_variables'(Vss, Ws),
    '@bindings1'(Vs, Ws),
    bindings1(Vss).

tree(_, S, S).
%tree('.', S, S).
%tree('.'(E0), S0, S) :-
%    succ(S1, S0),
%    tree(E0, S1, S).
%tree('.'(E0,E1), S0, S) :-
%    succ(S1, S0),
%    tree(E0, S1, S2),
%    tree(E1, S2, S).
tree(','(E0,E1), S0, S) :-
    succ(S1, S0),
    tree(E0, S1, S2),
    tree(E1, S2, S).
%tree('.'(E0,E1,E2), S0, S) :-
%    succ(S1, S0),
%    tree(E0, S1, S2),
%    tree(E1, S2, S3),
%    tree(E2, S3, S).

%equation(_=_).
%equation(_='.').
%equation(_='.'(_)).
equation(_='.'(A,B)) --> [bindings0([A,B])].
equation(_=','(A,B)) --> [bindings0([A,B])].
% equation(_='.'(_,_,_)).

done :-
    true.
done :-
    halt(1).

test0(Nth, E0, E1, E2) :-
    \+ variant(E0, E1),
    portray_clause(user_output, [0,Nth,E0,E1,E2]),
    *halt(1).
test0(Nth, E0, E1, E2) :-
    E0 == E1,
    portray_clause(user_output, [0,Nth,E0,E1,E2]),
    *halt(1).
test0(Nth, E0, E1, E2) :-
    \+ variant(E0, E2),
    portray_clause(user_output, [1,Nth,E0,E1,E2]),
    *halt(1).
test0(Nth, E0, E1, E2) :-
    \+ variant(E1, E2),
    portray_clause(user_output, [2,Nth,E0,E1,E2]),
    *halt(1).

test0 :-
%?-
    stream_property(So, alias(user_error)),
    % foldl(succ, 0, N),
    integer_between(0, 7, N),
    portray_clause(So, *N),
    call_nth(tree(E0, N, 0), Nth),
    '$unique_variables'(E0, Vs),
    bindings0(Vs),
    % '$gc',
    '$twin'(E0, E1),
    %%
        %'$unique_variables'(E0, Vs0),
        %'$unique_variables'(E1, Vs1),
        %list_append(Vs0, Vs1, Ws0),
        %\+ '$uniques'(Ws0, Ws0),
    %%
        \+ variant(E0, E1),
    %%
    portray_clause(So, [N-Nth,E0,E1]),
    done. %.

element(Nth, [E0|_], [E1|_], [E2|_]) :-
    test0(Nth, E0, E1, E2).
element(Nth, [_|Es0], [_|Es1], [_|Es2]) :-
    element(Nth, Es0, Es1, Es2).

pair_key_value(K-V, K, V).

test1 :-
%?-
    stream_property(So, alias(user_error)),
    N = 3,
    integer_between(0, 4, N),
    list_length(Gs0, N),
    portray_clause(So, *N),
    call_nth(phrase(map(equation, Gs0), Hs0), Nth),
    % portray_clause(So, N-Nth),
    '$unique_variables'(Gs0, Vs0),
    Hs0 = Hs0, bindings0(Vs0), %0
    % list_map(call, Hs0), list_map('$unique_variables', Gs0, Vss0), bindings1(Vss0), %1
    '$copy'(Gs0-Vs0, Gs1-Vs1),
    % portray_clause(So, [N-Nth,Gs0]),
    list_map(call, Gs1),
    % acyclic(Gs1),
    list_nth0(O, Vs1, E1),
    '$nonvariable'(E1),
    list_nth0(O, Vs0, E0), portray_clause(So, [N-Nth,Gs0,E0]),
    '$twin'(E1, E2),
    %%
        %'$unique_variables'(E1, Vs3),
        %'$unique_variables'(E2, Vs4),
        %list_append(Vs3, Vs4, Vs5),
        %\+ '$uniques'(Vs5, Vs5),
    %%
        \+ variant(E1, E2),
    %%
    list_nth0(O, Vs0, E0), portray_clause(So, [N-Nth,Gs0,E0]),
    done. %.

%test2 :-
%    integer_between(0, 4, N),
%    list_length(Gs, N),
%    portray_clause(user_error, N),
%    call_nth(list_map(equation, Gs), Nth),
%    '$unique_variables'(E0, Vs),
%    bindings(Vs),
%    list_map(call, Gs),
%    '$gc',
%    test2(Gs).
%
%test2(E) :-
%    '$copy0'(E, _).
%test2(E) :-
%    '$copy'(E, _).
