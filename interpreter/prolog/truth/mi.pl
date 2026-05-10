:- library("list").

mi(G, Truth) :-
    '@mi'([G], Truth).

'@mi'([], true).
'@mi'([G0|Gs0], Truth) :-
    findall(c(G0,Gs), head_body(G0, Gs, Gs0), Gss0),
    '@continuation'(G0, Gss0, Truth).

'@continuation'(G0, [], false(G0)).
'@continuation'(G0, [Gs0|Gss0], Truth) :-
    list_element([Gs0|Gss0], c(G0,Gs)),
    '@mi'(Gs, Truth).

head_body(true, Gs, Gs).
head_body((G0,G), [G0,G|Gs], Gs).
head_body(=(E,E), Gs, Gs).
head_body(p(a), Gs, Gs).
head_body(p(b), Gs, Gs).
head_body(q(_), Gs, Gs).
head_body(q(0), Gs, Gs).
head_body(element([E|_], E), Gs, Gs).
head_body(element([_|Es], E), [element(Es, E)|Gs], Gs).
