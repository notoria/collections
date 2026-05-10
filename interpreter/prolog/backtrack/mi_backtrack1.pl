% pr(A/N, [Cl|Cls]). Cs=cl(Head, Body, Rs), append(_, Rs, Body).

% [[]|Gss] -> [Gs|Gss]
% [[element("ab", E)]|Gss] -> [[], [element("b", E)]|Gss] -> [[element("b", E)]|Gss] -> [[], [element([], E)]|Gss] -> [[element([], E)]|Gss]

% Reify backtracking.
mi(G) :-
    mi_([[G]]).

mi_([[]|_]).
mi_([Gs0|Gss0]) :-
    writeq([goal, [Gs0|Gss0]]), nl,
    findall(Gs, step(Gs0, Gs), Gss, Gss0),
    mi_(Gss).

step([G|Gs0], Gs) :-
    head_body(G, Gs, Gs0).

head_body(true, Rs, Rs).
head_body(element([A|_], A), Rs, Rs).
head_body(element([_|As], A), [element(As, A)|Rs], Rs).
