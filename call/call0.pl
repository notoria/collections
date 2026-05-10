:- dynamic('$exec'/1).

exec(Goal) :-
    asserta((
        '$exec'(Goal) :-
            retract(('$exec'(_) :- _)),
            !,
            Goal
    )),
    '$exec'(Goal).
