% Question: https://stackoverflow.com/questions/68692599/safe-sorting-of-terms

sort_si(As0, _) :-
    '$skip_max_list'(_, _, As0, As),
    var(As),
    throw(error(instantiation_error, sort_si/2)).
sort_si(As0, _) :-
    '$skip_max_list'(_, _, As0, As),
    As \= [],
    throw(error(type_error(As0), sort_si/2)).
sort_si(As0, _) :-
    % \+ map(nonvar, As0),
    element(As0, A),
    var(A),
    throw(error(instantiation_error, sort_si/2)).
sort_si(As0, As) :-
    sort(As0, As1),
    catch(
        check(As1),
        error(instantiation_error, _),
        throw(error(instantiation_error, sort_si/2))
    ),
    As = As1.

check([A|As]) :-
    check_(As, A).

check_([], _).
check_([A|As], A0) :-
    lt(A0, A),
    check_(As, A).
