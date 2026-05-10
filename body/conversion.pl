:- use_module(library(iso_ext)).
:- use_module(library(lists)).

is_convertible_term(T) :-
    catch((! ; T), error(type_error(callable,_),_), false).
% is_convertible_term(T) :-
%     var(T), !.
% is_convertible_term(T) :-
%     T =.. [N,T0,T1],
%     member(N, [',',;,->]), !,
%     maplist(is_convertible_term, [T0,T1]).
% is_convertible_term(T) :-
%     callable(T).

is_body(T) :-
    \+ \+ (
        term_variables(T, Vs),
        append(Vs, _, [0|Vs]),
        is_convertible_term(T)
    ).

/*
is_convertible_term(T) :-
    vcount(T, 0, _).

is_body(T) :-
    vcount(T, 0, 0).

vcount(T, S0, S) :-
    var(T), !,
    succ(S0, S).
vcount(T, S0, S) :-
    T =.. [N,T0,T1],
    member(N, [',',;,->]), !,
    vcount(T0, S0, S1),
    vcount(T1, S1, S).
vcount(T, S, S) :-
    functor(T, N, _),
    atom(N).
%*/
