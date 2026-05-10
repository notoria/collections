% Meta-interpeter.
solve(G0) :-
    member(T, [true,(_,_)]),
    subsumes_term(T, G0), !,
    clause(G0, G),
    solve(G).
solve(true).
solve((G0, G)) :-
    solve(G0),
    solve(G).

% Partial Solver
psolve(G0, R0) :-
    member(T, [true,(_,_)]),
    subsumes_term(T, G0), !,
    clause(G0, G),
    psolve(G, R0).
psolve(G, G) :-
    '$suspend'(G), !.
psolve(true, true).
psolve((G0, G), (R0, R)) :-
    psolve(G0, R0),
    psolve(G, R).
