:- op(600, xfy, :).
:- op(950, fy, *).

*(_).

modules([
    m(
        list,
        [element/2,map/2,map/3,map/4],
        [
            c(element([A|_], A), Rs, Rs),
            c(element([_|As], A), [list:element(As, A)|Rs], Rs),
            c(map(G, []), Rs, Rs),
            c(map(G, [A|As]), [control:call(G, A), list:map(G, As)|Rs], Rs),
            c(map(G, [], []), Rs, Rs),
            c(map(G, [A0|As0], [A|As]), [control:call(G, A0, A), list:map(G, As0, As)|Rs], Rs),
            c(map(G, [], [], []), Rs, Rs),
            c(map(G, [A0|As0], [A1|As1], [A|As]), [control:call(G, A0, A1, A), list:map(G, As0, As1, As)|Rs], Rs),
            c(map(G, [], [], [], []), Rs, Rs),
            c(map(G, [A0|As0], [A1|As1], [A|As]), [control:call(G, A0, A1, A), list:map(G, As0, As1, As)|Rs], Rs)
        ]
    )
]).

/*
p :-
    (a -> (b, ! ; c) ; d).
    % (a -> (b -> true ; c) ; d).
p :-
    e.

p0 :-
    (a -> (b -> true ; c ; e) ; d ; e).
% (a, !, b, ! ; a, !, (c ; e) ; d ; e).

% (a, !, (b, ! ; c ; e) ; d ; e).

q :-
    (a -> b ; c).
q :-
    d.

q0 :-
    (   (a -> b ; c)
    ;   d
    ).
    % (a -> (b ; d) ; c ; d).

r :-
    a, (b -> c ; d), e.
% (a, b, !, c
%*/

load(Paths) :-
    load(Paths, []).

load([], Ms) :-
    mi(Ms, [G]).

mi(G) :-
    modules(Ms),
    mi(Ms, [G]).

mi(Ms, Gs) :-
    false,
    % writeq(Ms), nl,
    writeq(Gs), nl,
    false.
mi(Ms, []).
mi(Ms, [A:G0|_]) :-
    element([var(A),var(G0)], G),
    call(G),
    throw(error(instantiation_error,control:(call/1))).
mi(Ms, [control:false|_]) :-
    !,
    false.
mi(Ms, [control:true|Gs]) :-
    !,
    mi(Ms, Gs).
mi(Ms, [control:G0|Gs]) :-
    mi_call(G0, G),
    !,
    mi(Ms, [G|Gs]).
mi(Ms, [control:(G0, G)|Gs]) :-
    !,
    mi(Ms, [G0,G|Gs]).
mi(Ms, [control:(G0 ; _)|Gs]) :-
    subsumes_term((_->_), G0),
    G0 = (G1->G),
    mi(Ms, [G1]),
    !,
    mi(Ms, [G|Gs]).
mi(Ms, [control:(G ; _)|Gs]) :-
    \+ subsumes_term((_->_), G0),
    mi(Ms, [G|Gs]).
mi(Ms, [control:(_ ; G)|Gs]) :-
    !,
    mi(Ms, [G|Gs]).
mi(Ms, [control:(G0 -> G)|Gs]) :-
    mi(Ms, [G0]),
    !,
    mi(Ms, [G|Gs]).
mi(Ms, [control:catch(G0, E, G)|Gs]) :-
    !,
    catch(mi(Ms, [G0|Gs]), E, mi(Ms, [G|Gs])).
mi(Ms, [control:throw(E)|_]) :-
    throw(E).
mi(Ms, [A:G|Gs0]) :-
    step(Ms, A, G, Gs, Gs0),
    mi(Ms, Gs).

agg(M, G, M:G).

constr(G) :-
    functor(G, call, N),
    N @> 0, !.
constr(false).
constr(true).
constr((_,_)).
constr((_;_)).
constr((_->_)).
constr(catch(_,_,_)).
constr(throw(_)).

mi_call(G0, G) :-
    functor(G0, call, N),
    N @> 0,
    G0 =.. [call|As],
    mi_call_(As, G), !.

mi_call_([M:G0|As0], M:G) :-
    G0 =.. [A|As1],
    append(As1, As0, As),
    G =.. [A|As].
mi_call_([G0|As0], G) :-
    G0 =.. [A|As1],
    append(As1, As0, As),
    G =.. [A|As].

step(Ms, A, G, Gs, Gs0) :-
    element(Ms, m(A, _, Cs)),
    !,
    findall(c(G, Hs, Hs0), element(Cs, c(G, Hs, Hs0)), Css),
    step(Css, G, Gs, Gs0).
step(_, M, G, _, _) :-
    functor(G, A, N),
    throw(error(existence_error(procedure,M:(A/N)),control:(call/1))).

step([Cs|Css], G, Gs, Gs0) :-
    step_(Css, G, Cs, Gs, Gs0).

step_([], G, c(G, Gs, Gs0), Gs, Gs0).
step_([_|_], G, c(G, Gs, Gs0), Gs, Gs0).
step_([Cs|Css], G, _, Gs, Gs0) :-
    step_(Css, G, Cs, Gs, Gs0).
