mi(G) :-
    mi_([G], []).

mi_([], _).
mi_([G0|Gs0], Hs0) :-
    \+ element(Hs0, G0),
    head_body(G0, Gs, Gs0),
    mi_(Gs, [G0|Hs0]).

mi(G) :-
    mi([G], []).

mi([], _).
mi([G|Gs], GGs) :-
    element(GGs, G0-G1),
    variant(G0, G),
    copy_term(Gs0, Gs1),
    solution(Gs1, G),
    mi(Gs, GGs).
mi([G0|Gs0], GGs0, GGs) :-
    copy_term(G0, G),
    head_body(G0, Gs, Gs0),
    mi(Gs, GGs0, GGs1),

insert(G0

solution([G0|Gs0], G) :-
    solution(Gs0, G0, G).
solution([], G, G).
solution([_|_], G, G).
solution([G0|Gs0], _, G) :-
    solution(Gs0, G0, G).

head_body(true, Rs, Rs).
head_body(element([A|_], A), Rs, Rs).
head_body(element([_|As], A), [element(As, A)|Rs], Rs).
head_body(repeat, Rs, Rs).
head_body(repeat, [repeat|Rs], Rs).
head_body(loop0, [loop0|Rs], Rs).
head_body(loop1(a), [loop1(a)|Rs], Rs).
head_body(loop2(a), [loop2(a)|Rs], Rs).
head_body(loop2(b), Rs, Rs).
