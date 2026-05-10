:- library("avlt").
:- library("list").

rule(A+B, C) :-
    ground(A+B),
    integer(A),
    integer(B), !,
    '$integer_add'(A, B, C).
rule(A+(B+C), (A+B)+C).
rule(0+A, A).
rule(A+B, B+A).

% rule(l(X,T), l(X,T)).
% rule(
%     sum(map(range(0,B),l(I,mod(I,M)))),
%     if(B/M>0,B/M*(B-1)*B/2,0)+if(mod(B,M)>0,(mod(B,M)-1)*mod(B,M)/2,0)
% ).
% rule(a(l(v(0)+c(1)),A0), a(E,A)).

term(T, T).
term(T0, T) :-
    rule(T0, T).
term(T0, T) :-
    nonvariable(T0),
    compound(T0),
    T0 =.. [A|Ts0],
    list_map(term, Ts0, Ts),
    T =.. [A|Ts].

next_term(Ts0, T) :-
    avlt_element(Ts0, T0, []),
    term(T0, T),
    \+ avlt_search(Ts0, T, []).

egg(T0, Ts) :-
    avlt_empty(Ts0),
    avlt_insert(T0, [], Ts0, Ts1),
    '@egg'(Ts0, Ts1, Ts2), !,
    avlt_keys(in, Ts2, Ts).

'@egg'(_, Ts0, Ts) :-
    avlt_element(Ts0, T0, []),
    term(T0, T),
    \+ avlt_search(Ts0, T, []), !,
    avlt_insert(T, [], Ts0, Ts1),
    '@egg'(Ts0, Ts1, Ts).
'@egg'(_, Ts, Ts).
