% Question: https://stackoverflow.com/questions/26720685/how-to-define-and-name-the-corresponding-safe-term-comparison-predicates-in-is

lt(U, V) :-
    U \== V,
    lt_(U, V).

lt_(U, V) :-
    U == V, !.
lt_(U, V) :-
    element([U, V], W),
    var(W), !,
    throw(error(instantiation_error, lt/2)).
lt_(U, V) :-
    functor(U, A, N),
    functor(V, A, N), !,
    U =.. [A|Us],
    V =.. [A|Vs],
    map(lt_, Us, Vs).
lt_(U, V) :-
    U @< V.
