mi(G) :-
    mi_([G], []).

mi_([], _).
mi_([G0|Gs0], Hs0) :-
    \+ element(Hs0, G0),
    head_body(G0, Gs, Gs0),
    mi_(Gs, [G0|Hs0]).

head_body(true, Rs, Rs).
head_body(element([A|_], A), Rs, Rs).
head_body(element([_|As], A), [element(As, A)|Rs], Rs).
head_body(repeat, Rs, Rs).
head_body(repeat, [repeat|Rs], Rs).
head_body(loop0, [loop0|Rs], Rs).
head_body(loop1(a), [loop1(a)|Rs], Rs).
head_body(loop2(a), [loop2(a)|Rs], Rs).
head_body(loop2(b), Rs, Rs).
