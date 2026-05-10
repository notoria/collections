'@exec'(G_0) :-
    G_0 \= (_,_),
    G_0 \= (_;_),
    G_0 \= (_->_),
    !,
    call(G_0).
'@exec'(G_0) :-
    compile(G_0).

exec(G_0) :-
    '$body'(G_0),
    !,
    '@exec'(G_0).
exec(G_0) :-
    throw(error(type_error(callable,G_0),call/1)).
