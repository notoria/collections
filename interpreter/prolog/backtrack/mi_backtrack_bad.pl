% pr(A/N, [Cl|Cls]). Cs=cl(Head, Body, Rs), append(_, Rs, Body).

% [[]|Gss] -> [Gs|Gss]
% [[element("ab", E)]|Gss] -> [[], [element("b", E)]|Gss] -> [[element("b", E)]|Gss] -> [[], [element([], E)]|Gss] -> [[element([], E)]|Gss]

% Reify backtracking.
mi(G) :-
    mi_([[G]]).

mi_([[]|_]).
mi_([[]|Gss]) :-
    mi_(Gss).
mi_([[G|Gs]|Gss]) :-
    findall(Hs, head_body(G, Hs, Gs), Hss, Gss),
    mi_(Hss).

head_body(true, Rs, Rs).
head_body(element([A|_], A), Rs, Rs).
head_body(element([_|As], A), [element(As, A)|Rs], Rs).
