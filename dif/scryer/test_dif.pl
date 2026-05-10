:- use_module(library(debug)).
:- use_module(library(between), [between/3]).
:- use_module(library(format), [portray_clause/2]).
:- use_module(library(iso_ext), [call_nth/2,copy_term/3]).
:- use_module(library(lists), [
    foldl/4,length/2,maplist/2,same_length/2,select/3
]).
:- use_module(dif).

goal_expansion(*_, true).

permutation(Es0, Es) :-
    same_length(Es0, Es),
    foldl(select, Es, Es0, []).

split([], [], []).
split([A|As], Bs, [A|Cs]) :-
    split(As, Bs, Cs).
split([A|As], [A|Bs], Cs) :-
    split(As, Bs, Cs).

alleq([]).
alleq([A|As]) :-
    split(As, Bs, Cs),
    maplist(=(A), Bs),
    alleq(Cs).

template(_=[_|_]).

test :-
    between(2, 4, Gn),
    portray_clause(user_error, Gn),
    length(Gs0, Gn),
    maplist(template, Gs0),
    Gs1 = [_=0,_=1|Gs0],
    term_variables(Gs1, Vs),
    call_nth(alleq(Vs), Nth),
    (   L = 10,
        ((Nth-1)>>L)<<L =:= Nth-1,
        portray_clause(user_error, nth-Nth),
        false
    ;   true
    ),
    \+ \+ (
        maplist(call, Gs1),
        acyclic_term(Gs1),
        * ground(Gs1)
    ),
    split(Gs0, _, [A=_,B=_]),
    A \== B,
    \+ \+ (
        maplist(call, Gs1),
        A \== B,
        * (   A = B
        ->  acyclic_term(Gs1)
        ;   true
        )
    ),
    permutation([dif2(A,B)|Gs1], Gs),
    % portray_clause(user_error, Gs),
    \+ maplist(call, Gs),
    portray_clause(user_output, Gs),
    halt.
