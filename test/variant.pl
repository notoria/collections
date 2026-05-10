:- library("list").
:- library("format").
:- flag(occurs_check, false).
:- op(975,  fx, *). *(_). goal_expansion(*_, true).

bindings0([]).
bindings0([A|As]) :-
    list_split(As, Bs, Cs),
    % list_map(dif(A), Bs),
    list_map(=(A), Cs),
    bindings0(Bs).

variant0(T0, T1) :-
    copy(T1, T2),
    subsumes(T0, T2),
    subsumes(T2, T0).

'@variant1'(T) :-
    '$unique_variables'(T, Vs),
    list_chain(succ, [0|Vs]).

%variant1(T0, T1) :-
%    findall(T0, '@variant1'(T0), [T2]),
%    findall(T1, '@variant1'(T1), [T3]),
%    T2 \== T3, !,
%    %portray_clause(user_error, T2-T3),
%    false.
%variant1(_0, _1).

equation(_='.'(_,_)).
equation(_=','(_,_)).

done :-
    true.
done :-
    halt(1).

test_variant(As, Bs) :-
    variant0(As, Bs),
    \+ variant(As, Bs).
test_variant(As, Bs) :-
    \+ variant0(As, Bs),
    variant(As, Bs).

test :-
    stream_property(So, alias(user_error)),
    integer_between(0, 4, N),
    list_length(Gs0, N),
    portray_clause(So, *N),
    call_nth(list_map(equation, Gs0), Nth),
    '$unique_variables'(Gs0, Vs0),
    bindings0(Vs0),
    '$copy'(Gs0-Vs0, Gs1-Vs1),
    % portray_clause(So, [N-Nth,Gs0]),
    list_map(call, Gs1),
    \+ acyclic(Gs1),
    list_nth0(O, Vs1, E1),
    '$nonvariable'(E1),
    % list_nth0(O, Vs0, E0), portray_clause(So, [N-Nth,Gs0,E0]),
    copy(E1, E2), '$unique_variables'(E1+E2, Ws), bindings0(Ws),
    test_variant(E1, E2),
    list_nth0(O, Vs0, E0), portray_clause(So, [N-Nth,Gs0,E0]),
    done. %.
