:- library("dcg").

duophrase(NT, As, Bs) :-
    duophrase(NT, As, [], Bs, []).

duophrase(NT, _, _, _, _) :-
    variable(NT),
    throw(error(instantiation_error,duophrase/5)).
duophrase(NT, As0, As, Bs0, Bs) :-
    catch(
        duodcg_cbody(NT, G, As0, As, Bs0, Bs),
        error(E,_),
        throw(error(E,duophrase/5))
    ), !,
    call(G).

:- op(1200, xfx, ++>).

duodcg_rule((NT0 ++> Body0), (NT :- Body)) :-
    duodcg_non_terminal(NT0, NT, As0, As, Bs0, Bs),
    duodcg_body(Body0, Body, As0, As, Bs0, Bs).

duodcg_callable(Term) :-
    \+ '$body'(Term),
    throw(error(type_error(callable,Term),_)).
duodcg_callable(_Term).

duodcg_non_terminal(NT0, NT, As0, As, Bs0, Bs) :-
    duodcg_callable(NT0),
    NT0 =.. [F|Args0],
    duodcg_append(Args0, [As0,As,Bs0,Bs], Args),
    NT =.. [F|Args].

duodcg_body(NT0, _, _, _, _, _) :-
    variable(NT0),
    throw(error(instantiation_error,duodcg_body/6)).
duodcg_body(NT0, NT, As0, As, Bs0, Bs) :-
    duodcg_constr(NT0),
    duodcg_cbody(NT0, NT, As0, As, Bs0, Bs).
duodcg_body(NT0, NT, As0, As, Bs0, Bs) :-
    \+ duodcg_constr(NT0),
    duodcg_non_terminal(NT0, NT, As0, As, Bs0, Bs).

duodcg_constr([]).
% duodcg_constr([_|_]).
duodcg_constr(_+_).
duodcg_constr((_,_)).
duodcg_constr((_;_)).
duodcg_constr({_}).
% duodcg_constr((_'|'_)).
duodcg_constr((_->_)).
% duodcg_constr(!).

duodcg_cbody(NT0, _, _, _, _, _) :-
    variable(NT0),
    throw(error(instantiation_error,duodcg_body/6)).
duodcg_cbody([], (As0=As,Bs0=Bs), As0, As, Bs0, Bs).
duodcg_cbody(Xs+Ys, G, As0, As, Bs0, Bs) :-
    G = (
        phrase(duodcg_sequence(Xs), As0, As),
        phrase(duodcg_sequence(Ys), Bs0, Bs)
    ).
duodcg_cbody({Goal}, _, _, _, _, _) :-
    \+ '$body'(Goal),
    throw(error(type_error(callable,Goal),duodcg_body/6)).
duodcg_cbody({Goal}, call(Goal), As, As, Bs, Bs).
duodcg_cbody((A0,B0), (A,B), As0, As, Bs0, Bs) :-
    duodcg_body(A0, A, As0, As1, Bs0, Bs1),
    duodcg_body(B0, B, As1, As, Bs1, Bs).
duodcg_cbody((A0;B0), (A;B), As0, As, Bs0, Bs) :-
    \+ subsumes((_->_), A0),
    duodcg_body(A0, A, As0, As, Bs0, Bs),
    duodcg_body(B0, B, As0, As, Bs0, Bs).
duodcg_cbody((A0->B0;C0), (A->B;C), As0, As, Bs0, Bs) :-
    duodcg_body(A0, A, As0, As1, Bs0, Bs1),
    duodcg_body(B0, B, As1, As, Bs1, Bs),
    duodcg_body(C0, C, As0, As, Bs0, Bs).
duodcg_cbody((A->B), Body, As0, As, Bs0, Bs) :-
    duodcg_body((A->B;{false}), Body, As0, As, Bs0, Bs).

duodcg_append([], Es, Es).
duodcg_append([E|Es0], Es1, [E|Es]) :-
    duodcg_append(Es0, Es1, Es).

duodcg_sequence([]) --> [].
duodcg_sequence([E|Es]) --> [E], duodcg_sequence(Es).

term_expansion(Term0, [Term|Terms], Terms) :-
    nonvariable(Term0),
    term_functor(Term0, (++>)/2),
    once(duodcg_rule(Term0, Term)).
