:- use_module(library(debug)).
:- use_module(library(lists)).


find_all(Template, Goal, Solutions) :-
    find_all(Template, Goal, Solutions, []).

find_all(_Template, _Goal, _Solutions, _Tail) :-
    asserta(holder(new)),
    false.
find_all(Template, Goal, _Solutions, _Tail) :-
    call(Goal),
    asserta(holder(s(Template))),
    false.
find_all(_Template, _Goal, Solutions, Tail) :-
    collect(Solutions0),
    reverse(Solutions0, Tail, Solutions).

:- dynamic(holder/1).

reverse([], Bs, Bs).
reverse([A|As], Bs0, Bs) :-
    reverse(As, [A|Bs0], Bs).

collect(Solutions) :-
    retract(holder(H)), !,
    solutions(H, Solutions).

solutions(new, []) :- !.
solutions(s(Template), [Template|Solutions]) :-
    collect(Solutions).


test(Ls) :-
    find_all(X, member(X, "abc"), Ls).
