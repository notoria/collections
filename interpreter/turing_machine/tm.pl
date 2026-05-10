:- library("dcg").
:- library("list").
:- flag(occurs_check, false).


% foldl(_G__3, [], S, S) --> [].
% foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(Q), [Q] --> [Q].
state(Q0, Q), [Q] --> [Q0].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tape.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

read(E)     --> state(s(_,E,_)).
write(E)    --> state(s(Ls,_,Rs), s(Ls,E,Rs)).
move(left)  --> state(s(Ls,E0,[E|Rs]), s([E0|Ls],E,Rs)).
move(right) --> state(s([E|Ls],E0,Rs), s(Ls,E,[E0|Rs])).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Machine.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

machine(Q0) -->
    { Zs = [0|Zs] },
    state(s(Zs,0,Zs)),
    next(Q0).

% next(G__1) --> state(Q), { portray_clause(user_error, G__1-Q), false }.
next(G__1) --> { '$stream_put'(char, stream(1), '.') }, read(E), call(G__1, E).
% next(G__1) --> read(E), call(G__1, E).
