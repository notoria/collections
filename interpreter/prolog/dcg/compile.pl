:- library("format").
% :- library("list.pl").
% :- library("dcg.pl").
:- include("../loader/loader").

:- include("duodcg").
:- include("clpz/ops").
:- include("clpz/iso_ops").


transform_clause(T, _) :-
    variable(T), !,
    throw(error(instantiation_error,transform_clause/2)).
transform_clause(H, T) :-
    H \= (_:-_), !,
    T = head_body(H,true).
transform_clause((H:-G0), head_body(H,G)) :-
    % portray_clause(user_error, body-G0),
    '$optimize_query'((?-G0), (?-G)),
    % G = G0,
    true.

transform_body(G, _) :-
    variable(G), !,
    throw(error(instantiation_error,transform_body/2)).
transform_body(G0, G) :-
    \+ list_element([(_,_),!,(_;_),(_->_)], G0), !,
    G = mi(G0).
transform_body(!, !).
transform_body((G0,G1), (G2,G3)) :-
    transform_body(G0, G2),
    transform_body(G1, G3).
transform_body((G0;G1), (G2;G3)) :-
    transform_body(G0, G2),
    transform_body(G1, G3).
transform_body((G0->G1), (G2->G3)) :-
    transform_body(G0, G2),
    transform_body(G1, G3).

term_pi(head_body(T,_), _) :-
    variable(T), !,
    throw(error(instantiation_error,term_pi/2)).
term_pi((head_body(T,_):-_), _) :-
    variable(T), !,
    throw(error(instantiation_error,term_pi/2)).
term_pi(head_body(H,_), pi(N/A)) :-
    term_functor(H, N/A).
term_pi((head_body(H,_):-_), pi(N/A)) :-
    term_functor(H, N/A).

transform_iso((H:-G), (head_body(H,true):-G)).

output(So, T) :-
    term_to_chars(T, [dquote(true)], Cs, ".\n"),
    list_map(put_char(So), Cs).


compiler :-
    phrase(load_from_stream(user_input), Cs0),
    expand_terms(Cs0, Cs1),
    list_map(transform_clause, Cs1, Cs),
    list_map(output(user_output), Cs).

iso :-
    phrase(load_from_stream(user_input), Cs0),
    list_map(transform_iso, Cs0, Cs),
    list_map(output(user_output), Cs).

pi :-
    phrase(load_from_stream(user_input), Cs),
    list_map(term_pi, Cs, PIs0),
    '$uniques'(PIs0, PIs),
    list_map(output(user_output), PIs).
