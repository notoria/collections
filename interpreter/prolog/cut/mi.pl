:- library("list").

mi(G) :-
    catch(catch(solve(G), cut, false), err(E), throw(E)).

solve(G0) :-
    term_functor(G0, F),
    F = call/A,
    A @> 0, !,
    G0 =.. [call|As],
    term_from_call(F, As, T),
    term_body(T, G1),
    '$optimize_body'(G1, G),
    solve(G).
solve(call(G0)) :-
    !,
    catch('$body'(G0), error(E,_), throw(err(error(E,call/1)))), !,
    '$optimize_body'(G0, G),
    catch(solve(G), cut, false).
solve(true) :-
    !.
solve(false) :-
    !,
    false.
solve(!).
solve(!) :-
    throw(cut).
solve((G0,G)) :-
    !,
    solve(G0),
    solve(G).
solve((G0->G;_)) :-
    catch(solve(G0), cut, false), !,
    solve(G).
solve((G;_)) :-
    \+ subsumes((_->_), G),
    solve(G).
solve((_;G)) :-
    !,
    solve(G).
solve((G0->G)) :-
    catch(solve(G0), cut, false), !,
    solve(G).
solve(catch(G, E, R)) :-
    !,
    catch(solve(G), err(E), solve(R)).
solve(throw(E)) :-
    !,
    throw(err(E)).
solve(G) :-
    catch(G, E, throw(err(E))).

term_from_call(F, [T|_], _) :-
    variable(T),
    throw(error(instantiation_error,F)).
term_from_call(F, [T|As], _) :-
    term_functor(T, N/_),
    \+ atom(N),
    throw(error(type_error(callable,T),F)).
term_from_call(F, [T0|As0], T) :-
    T0 =.. As1,
    list_append(As1, As0, As),
    T =.. As.

term_body(F, T, G) :-
    catch('$body'(T), error(E,_), throw(error(E,F))), !,
    G = T.
term_body(F, T, _) :-
    throw(error(type_error(callable,T),F)).
