mi(G) :-
    foldl(solve, _, [G], []).

solve(G, Gs) :-
    foldl(solve, Gs, [G], []).

% solve(G, [G|_], _) :-
%     '$variable'(G), !,
%     throw(error(instantiation_error,solve/3)).
% solve(false, [false|_], _) :-
%     !, false.
solve(true, [true|Gs], Gs).
solve((G0,G1), [(G0,G1)|Gs], [G0,G1|Gs]).
solve(element([E|Es],E), [element([E|Es],E)|Gs], Gs).
solve(element([E0|Es],E), [element([E0|Es],E)|Gs], [element(Es,E)|Gs]).
