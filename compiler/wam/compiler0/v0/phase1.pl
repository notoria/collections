% First processing?

phase1(T, C) :-
    phrase(phase1(T), [C]).

phase1(T) -->
    { variable(T) }, !,
    { throw(error(instantiation_error,phase1//1)) }.
% phase1(H) -->
%     { \+ list_element([(_:-_),(?-_)], H) }, !,
%     [c(H,[])].
phase1((H:-B)) -->
    { phrase(unfold_conjunction(B), Gs) },
    [c(H,Gs)].
% phase1((?-B)) -->
%     { phrase(unfold_conjunction(B), Gs) },
%     [q(Gs)].

unfold_conjunction(G) -->
    { variable(G) }, !,
    { throw(error(instantiation_error,unfold_conjunction//1)) }.
unfold_conjunction(G) -->
    { G \= (_,_) }, !,
    [G].
unfold_conjunction((G0, G)) -->
    unfold_conjunction(G0),
    unfold_conjunction(G).
