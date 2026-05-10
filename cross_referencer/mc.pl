% Any term that contains a goal cannot be observed (need to handle `=../2`,
% `arg/3`, `functor/2`, `write_to_stream/3`).

clauses_mc(Cs, Ms) :-
    clauses_mc_(
        [],
        Cs, [
            findall(?,0,?,?),
            findall(?,0,?),call_nth(0,?),->(0, 0),;(0, 0),','(0, 0)
        ],
        Ms
    ),
    term_variables(Ms, Vs),
    map(=(?), Vs).

clauses_mc_(Visited, [], Ms, Ms).
clauses_mc_(Visited, [C|Cs], Ms0, Ms) :-
    

head(T, _) :-
    var(T),
    throw(error(instantiation_error, head/2)).
head((Head :- _), Head) :- !.
head(Head, Head).

goals(

cont(G_0, cont(G_0)) :-
    call(G_0).
