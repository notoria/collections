mi0(G) :-
    foldl(solve0, _, [G], []).

solve0(G0, [G0|Gs0], Gs) :-
    head_body(G0, Gs, Gs0).

% head_body(G, _, _) :-
%     '$variable'(G), !,
%     throw(error(instantiation_error,solve/3)).
% head_body(false, _, _) :-
%     !, false.
head_body(true, Gs, Gs).
head_body((G0,G1), [G0,G1|Gs], Gs).
head_body(p(a), Gs, Gs).
head_body(p(b), Gs, Gs).
head_body(element([E|_],E), Gs, Gs).
head_body(element([_|Es],E), [element(Es,E)|Gs], Gs).

mi1(G) :-
    foldl(solve1, Hs0, s([G],Hs0), s([],_)).

solve1(G0, s([G0|Gs0],[_|Hs]), s(Gs,Hs)) :-
    % copy_term(G0, G), % For attributes.
    head_body(G0, Gs, Gs0),
    next(Gs, Hs).

next([], []).
next([_|_], [_|_]).
