:- use_module(library(between)).
:- use_module(library(lists)).
:- use_module(call_nth).
:- op(975,  fx, *). *(_). goal_expansion(*_, true).


succ(S0, S) :-
    var(S0),
    var(S),
    throw(error(instantiation_error,succ/2)).
succ(S0, S) :-
    integer(S0), !,
    S is S0+1.
succ(S0, S) :-
    integer(S), !,
    S0 is S-1,
    S0 >= 0.

split([], [], []).
split([A|As], Bs, [A|Cs]) :-
    split(As, Bs, Cs).
split([A|As], [A|Bs], Cs) :-
    split(As, Bs, Cs).

bindings([]).
bindings([A|As]) :-
    split(As, Bs, Cs),
    % maplist(dif(A), Bs),
    maplist(=(A), Cs),
    bindings(Bs).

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
equation(_='.'(_,_)).
equation(_=','(_,_)).
% equation(_='.'(_,_,_)).

%equation(unify_with_occurs_check(_,_)).
%equation(unify_with_occurs_check(_,'.')).
%equation(unify_with_occurs_check(_,'.'(_))).
%equation(unify_with_occurs_check(_,'.'(_,_))).
%equation(unify_with_occurs_check(_,','(_,_))).
% equation(unify_with_occurs_check(_,'.'(_,_,_))).

variant(T0, T1) :-
    copy_term(T1, T2),
    subsumes_term(T0, T2),
    subsumes_term(T2, T0).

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
    between(0, 7, N),
    portray_clause(So, *N),
    call_nth(tree(E0, N, 0), Nth),
    term_variables(E0, Vs),
    bindings(Vs),
    copy_term(E0, E1),
    %%
        %term_variables(E0, Vs0),
        %term_variables(E1, Vs1),
        %append(Vs0, Vs1, Ws0),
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
    between(0, 4, N),
    length(Gs0, N),
    portray_clause(So, *N),
    call_nth(maplist(equation, Gs0), Nth),
    % portray_clause(So, N-Nth),
    term_variables(Gs0, Vs0),
    bindings(Vs0),
    copy_term(Gs0-Vs0, Gs1-Vs1),
    % portray_clause(So, [N-Nth,Gs0]),
    maplist(call, Gs1),
    %acyclic_term(Gs1),
    nth0(O, Vs1, E1),
    nonvar(E1),
    % nth0(O, Vs0, E0), portray_clause(So, [N-Nth,Gs0,E0]),
    copy_term(E1, E2),
    %%
        %term_variables(E1, Vs3),
        %term_variables(E2, Vs4),
        %append(Vs3, Vs4, Vs5),
        %term_variables(E1+E2, Vs6),
        %\+ term_variables(Vs5, Vs6),
    %%
        \+ variant(E1, E2),
    %%
    nth0(O, Vs0, E0), portray_clause(So, [N-Nth,Gs0,E0]),
    done. %.

%test2 :-
%    between(0, 4, N),
%    length(Gs, N),
%    portray_clause(user_error, N),
%    call_nth(maplist(equation, Gs), Nth),
%    term_variables(E0, Vs),
%    bindings(Vs),
%    maplist(call, Gs),
%    test2(Gs).
%
%test2(E) :-
%    '$copy0'(E, _).
%test2(E) :-
%    '$copy'(E, _).
