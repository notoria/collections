:- library("dcg").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    5.1.1 Translation phase 6
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

phase6(Ts0, Ts) :-
    phrase(phase6(Ts0), Ts).

phase6(Ts) -->
    { \+ ground(Ts) }, !,
    { throw(error(instantiation_error,phase6//1)) }.
phase6(Ts) -->
    phase6_(Ts).

phase6_([]) --> [].
phase6_([token(string,Cs0),token(string,Cs1)|Ts]) -->
    !, { list_append(Cs0, Cs1, Cs) }, [token(string,Cs)], phase6_(Ts).
phase6_([T|Ts]) --> [T], phase6_(Ts).
