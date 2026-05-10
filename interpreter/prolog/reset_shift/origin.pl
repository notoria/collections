eval(G) :-
    eval(G,Signal),
    (   Signal = shift(Term,Cont) ->
        format(’ERROR: Uncaught ‘reset(˜w)\’.\n’,[Term]),
        fail
    ;
        true
    ).
eval(shift(Term),Signal) :- !,
    Signal = shift(Term,true).
eval(reset(G,Cont,Term),Signal) :- !,
    eval(G,Signal1),
    (   Signal1 = ok ->
        Cont = 0,
        Term = 0
    ;
        Signal1 = shift(Term,Cont)
    ),
    Signal = ok.
eval(call_continuation(Goal),Signal) :- !,
    eval(Goal,Signal).
eval((G1,G2),Signal) :- !,
    eval(G1,Signal1),
    (   Signal1 = ok ->
        eval(G2,Signal)
    ;
        Signal1 = shift(Term,Cont),
        Signal = shift(Term,(Cont,G2))
    ).
eval(Goal,Signal) :-
    built_in_predicate(Goal),
    !,
    call(Goal),
    Signal = ok.
eval(Goal,Signal) :-
    clause(Goal,Body),
    eval(Body,Signal).
