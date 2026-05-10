:- library("format").
:- library("dcg").
:- library("list").

mi(G) :-
    mi([], G).

mi(_, G) :-
    variable(G), !,
    throw(error(instantiation_error,call/1)).
mi(Gs, G) :-
    \+ control(G),
    list_element(Gs, G0),
    variant(G0, G), !,
    false.
mi(Gs, G) :-
    control(G), !,
    mi_control(Gs, G).
mi(Gs, H) :-
    copy(H, G0),
    findall((H:-G), db((H:-G)), Cs),
    list_element(Cs, (H:-G)),
    mi([G0|Gs], G).

mi_control(_, true) :-
    true.
mi_control(_, false) :-
    false.
mi_control(Gs, (G0,G1)) :-
    mi(Gs, G0),
    mi(Gs, G1).
mi_control(Gs, (G;_)) :-
    mi(Gs, G).
mi_control(Gs, (_;G)) :-
    mi(Gs, G).

control(true).
control(false).
% control(!).
control((_,_)).
control((_;_)).

db((p(a) :- true)).
db((p(b) :- true)).
db((p(c) :- true)).
db((q(_) :- true)).
db((q(a) :- true)).
db((q(a) :- true)).
db((member(E, [E|_]) :- true)).
db((member(E, [_|Es]) :- member(E, Es))).
db((repeat :- true)).
db((repeat :- repeat)).
db((loop :- loop)).
