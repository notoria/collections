:- library("list").
:- library("dcg").
:- include("loader").


map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

make(PIs, Cs0, Cs) :-
    phrase(make(PIs, Cs0), Cs).

make(PIs, Cs0) -->
    map(make_pi, PIs),
    map(make_cl, Cs0).

make_pi(N/A) --> { term_functor(T, N/A) }, [(mi(T):-T)].

make_cl(T) -->
    { variable(T) }, !,
    { throw(error(instantiation_error,make_cl//1)) }.
make_cl(H) -->
    { term_functor(H, N/A), dif(N/A,(:-)/2) },
    [mi(H)].
make_cl((H:-G0)) -->
    {   phrase(unfold_and(G0), Gs0),
        list_map('@make_cl', Gs0, Gs1),
        list_reversed(Gs1, [G1|Gs]),
        list_foldr(mk_conj, Gs, G1, G)
    },
    [(mi(H):-G)].

'@make_cl'(G, mi(G)).

mk_conj(G, S, (G,S)).

unfold_and(G) --> { \+ subsumes((_,_), G) }, !, [G].
unfold_and((G0,G1)) --> unfold_and(G0), unfold_and(G1).

transform_clause(T, _) :-
    variable(T), !,
    throw(error(instantiation_error,transform_clause/2)).
transform_clause(H, T) :-
    H \= (_:-_), !,
    T = mi(H).
transform_clause((H:-G0), (mi(H):-G)) :-
    transform_body(G0, G).

transform_body(G, _) :-
    variable(G), !,
    throw(error(instantiation_error,transform_body/2)).
transform_body(G0, G) :-
    \+ list_element([(_,_),!], G0), !,
    G = mi(G0).
transform_body(!, !).
transform_body((G0,G1), (G2,G3)) :-
    transform_body(G0, G2),
    transform_body(G1, G3).

:- library("format").

% Compile a meta-interpreter
test :-
    Path = "/home/begin/.ordines/library/list.pl",
    phrase(load_from_file(Path), Cs0),
    list_map('$term_expand', Cs0, Css0), list_append(Css0, Cs1),
    % expand_terms(Cs0, Cs1),
    list_map(transform_clause, Cs1, Cs),
    % make([], Cs1, Cs),
    list_map(portray_clause(user_output), Cs),
    false.
