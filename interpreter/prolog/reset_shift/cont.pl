:- library("list").
:- library("format").

% mi(G) :-
%     mi(G, Signal),
%     (   Signal = shift(Term,Cont) ->
%         list_map(put_char, "Error: uncaught reset\n"),
%         false
%     ;
%         true
%     ).

mi(call(G), Signal) :- !,
    mi(G, Signal).
mi(true, Signal) :- !,
    Signal = none.
mi(false, _) :- !,
    false.
mi((G0,G), Signal) :- !,
    mi_conj(G0, none, Signal0),
    mi_conj( G, Signal0, Signal).
    % mi(G0, Signal0),
    % mi_conj_(Signal0, G, Signal).
mi(shift(Term), Signal) :- !,
    Signal = shift(true,Term).
mi(reset(G,Cont,Term), Signal) :- !,
    mi(G, Signal0),
    mi_reset(Signal0, Term, Cont),
    Signal = none.
% mi(Goal, Signal) :-
%     built_in_predicate(Goal),
%     !,
%     call(Goal),
%     Signal = none.
mi(Goal, Signal) :-
    % head_body(Goal, Body),
    findall(Goal-Body, head_body(Goal, Body), GBodies),
    list_element(GBodies, Goal-Body),
    mi(Body, Signal).

mi_reset(none, _, none).
mi_reset(shift(Cont,Term), Term, cont(Cont)).

mi_conj(G, none, Signal) :-
    mi(G, Signal).
mi_conj(G, shift(Cont,Term), shift((Cont,G),Term)).

mi_conj_(none, G, Signal) :-
    mi(G, Signal).
mi_conj_(shift(Cont,Term), G, shift((Cont,G),Term)).


:- op(950, fx, *).

head_body(*(_), true).
head_body(p(a), true).
head_body(p(b), true).
head_body(q(_), true).
head_body(q(0), true).
head_body(w(T), true) :-
    portray_clause(user_output, T).
% head_body(p, (
%     reset(q, Cont, Term),
%     w(Term),
%     w(Cont),
%     w(endp)
% )).
head_body(p, (
    reset(q, cont(Cont), Term),
    w(Term),
    call(Cont),
    w(endp)
)).
head_body(q, (
    w(a),
    *shift(qterm),
    w(b)
)).

test :-
    mi(p, Signal),
    portray_clause(user_output, Signal).
