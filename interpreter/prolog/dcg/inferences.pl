:- library("dcg").
:- library("list").

mi(G, _) -->
    { variable(G) }, !,
    { throw(error(instantiation_errorr,mi//1)) }.
mi(true, true) -->
    !.
mi(false, false) -->
    !.
mi((G0,G), Truth) -->
    % !, mi(G0, true), mi(G, Truth).
    !, mi(G0, Truth0), mi_conj(G, Truth0, Truth).
mi(G0, Truth) -->
    [G0], { findall(G0-G, head_body(G0, G), GGs), GGs \== [] }, !,
    { list_element(GGs, G0-G) },
    mi(G, Truth).
mi(G0, false) --> [G0].

mi_conj(_, false, false) --> [].
mi_conj(G, true, Truth) --> mi(G, Truth).

head_body(p(a), true).
head_body(p(b), true).
head_body(member(E, [E|_]), true).
head_body(member(E, [_|Es]), member(E, Es)).
