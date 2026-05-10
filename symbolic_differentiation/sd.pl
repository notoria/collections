:- library("is").
:- library("reif").
:- library("avlt").
:- library("format").

derivative(X, ?(X0), E) :-
    if_(X=X0, E = #(1), E = #(0)).
derivative(X, -E0, -E1) :-
    derivative(X, -E0, -E1).
derivative(X, E0+E1, E2+E3) :-
    derivative(X, E0, E2),
    derivative(X, E1, E3).
derivative(X, E0-E1, E2-E3) :-
    derivative(X, E0, E2),
    derivative(X, E1, E3).
derivative(X, E0*E1, E2*E1+E0*E3) :-
    derivative(X, E0, E2),
    derivative(X, E1, E3).
derivative(X, E0/E1, (E2*E1-E0*E3)/(E1*E1)) :-
    derivative(X, E0, E2),
    derivative(X, E1, E3).
% derivative(X, exp(E0), E1*exp(E0)) :-
%     derivative(X, E0, E1).
% derivative(X, ln(E0), E1/E0) :-
%     derivative(X, E0, E1).

simplified(E0, E) :-
    avlt_empty(Es0),
    size(E0, S0),
    avlt_insert(S0-E0, [], Es0, Es1),
    simplifier(Es1, Es),
    avlt_list(in, lr, key, Es, Fs), portray_clause(user_error, Fs),
    avlt_minimum(Es, _-E, _).

simplifier(Es0, Es) :-
    avlt_element(in, lr, key, Es0, _-E0),
    simplify(E0, E1),
    size(E1, S),
    \+ avlt_search(Es0, S-E1, _), !,
    avlt_insert(S-E1, [], Es0, Es1),
    simplifier(Es1, Es).
simplifier(Es, Es).

% no operation.
simplify(?(V), ?(V)).
simplify(#(C), #(C)).
% constants
simplify(- #(C0), #(C)) :-
    C is -C0.
simplify(#(C0)+ #(C1), #(C)) :-
    C is C0+C1.
simplify(#(C0)- #(C1), #(C)) :-
    C is C0-C1.
simplify(#(C0)* #(C1), #(C)) :-
    C is C0*C1.
simplify(#(C0)/ #(C1), #(C)) :-
    C is C0/C1.
% constant & variable
simplify(#(0)+E, E).
simplify(E- #(0), E).
simplify(#(0)-E, -E).
simplify(#(0)*E, #(0)).
simplify(#(1)*E, E).
simplify(E/ #(1), E).
% variables
simplify(E0+E1, E) :-
    if_(E0=E1, E = #(2)*E0, (simplify(E0, E2), simplify(E1, E3), E = E2+E3)).
simplify(E0-E1, E) :-
    if_(E0=E1, E = #(0), (simplify(E0, E2), simplify(E1, E3), E = E2-E3)).
simplify(E0*E1, E2*E3) :-
    simplify(E0, E2),
    simplify(E1, E3).
simplify(E0/E1, E2/E3) :-
    simplify(E0, E2),
    simplify(E1, E3).
% % commutativity
% simplify(E0+E1, E1+E0).
% simplify(E0*E1, E1*E0).
% % associativity
% simplify(E0+(E1+E2), (E0+E1)+E2).
% simplify((E0+E1)+E2, E0+(E1+E2)).
% simplify(E0*(E1*E2), (E0*E1)*E2).
% simplify((E0*E1)*E2, E0*(E1*E2)).
% simplify(E0*(E1+E2), E0*E1+E0*E2).
% simplify(E0*E1+E0*E2, E0*(E1+E2)).

size(E, S) :-
    size(E, 0, S).

size(#(_), S, S).
size(?(_), S, S).
size(E0+E1, S0, S) :-
    succ(S0, S1),
    size(E0, S1, S2),
    size(E1, S2, S).
size(E0-E1, S0, S) :-
    succ(S0, S1),
    size(E0, S1, S2),
    size(E1, S2, S).
size(E0*E1, S0, S) :-
    succ(S0, S1),
    size(E0, S1, S2),
    size(E1, S2, S).
size(E0/E1, S0, S) :-
    succ(S0, S1),
    size(E0, S1, S2),
    size(E1, S2, S).
