% Reify backtracking.
mi(G) :-
    % term_variables(G, Bs0),
    % Bs =.. [vs|Bs0],
    % solver([[G]-Bs], Bs).
    solver([[G]-G], G).

solver([[]-Bs|_], Bs).
solver([Gs0-Bs0|Gss0], Bs) :-
    step(Gs0, Bs0, Gss0, Gss),
    solver(Gss, Bs).

step([], _, Gss, Gss).
step([G0|Gs0], Bs0, Gss0, Gss) :-
    findall(Gs-Bs0, head_body(G0, Gs, Gs0), Gss, Gss0).

head_body(true, Gs, Gs).
head_body(element([E|_],E), Gs, Gs).
head_body(element([_|Es],E), [element(Es,E)|Gs], Gs).
