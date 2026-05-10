:- library("list").

mi(G) :-
    variable(G), !,
    throw(error(instantiation_error,mi/1)).
mi(G) :-
    false,
    writeq(G), nl,
    false.
mi(G0) :-
    '$term_functor'(G0, call, A0),
    A0 @> 0, !,
    '$term_univ'(G0, [call,F|As0]),
    '$term_univ'(F, [N|As1]),
    list_append(As1, As0, As),
    '$term_univ'(G, [N|As]),
    mi(G).
mi(false) :- !,
    false.
mi(true) :- !.
mi((G0,G)) :- !,
    mi(G0),
    mi(G).
mi((G0->G;_)) :-
    mi(G0), !,
    mi(G).
mi((G;_)) :-
    \+ subsumes((_->_), G),
    mi(G).
mi((_;G)) :- !,
    mi(G).
mi((G0->G)) :- !,
    mi(G0), !,
    mi(G).
% mi(G) :-
%     '$term_functor'(G, N, A),
%     '$term_functor'(F, N, A),
%     head_body((F:-_)), !,
%     head_body((G:-B)),
%     mi(B).
mi(G) :-
    term_functor(G, PI),
    term_functor(F, PI),
    head_body((F:-_)), !,
    findall((G:-B), head_body((G:-B)), HBs),
    list_element(HBs, (G:-B)),
    mi(B).
mi(G) :-
    term_functor(G, PI),
    throw(error(existence_error(procedure,PI),mi/1)).

head_body((=(E,E) :- true)).
head_body((p(a) :- true)).
head_body((p(b) :- true)).
head_body((q(_) :- true)).
head_body((q(0) :- true)).
head_body((element([E|_], E) :- true)).
head_body((element([_|Es], E) :- element(Es, E))).
