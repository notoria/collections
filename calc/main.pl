#!/usr/bin/swipl -f

:- set_prolog_flag(verbose, silent).

%:- initialization main.

is_number(X) :- X in inf..sup.

% der(E,X,D) means that the derivative E with respect of X is D

der(X,X,1):- !.
der(C,_,0):- number(C).
der(A+B,X,DA+DB):- der(A,X,DA), der(B,X,DB).
der(A-B,X,DA+DB):- der(A,X,DA), der(B,X,DB).
der(A*B, X, A*DB+B*DA):- der(A,X,DA), der(B,X,DB).
der(sin(A),X,cos(A)*DA):- der(A,X,DA).
der(cos(A),X,-sin(A)*DA):- der(A,X,DA).
der(e^A,X,DA*e^A):- der(A,X,DA).
der(ln(A),X,DA*1/A):- der(A,X,DA).

simplify(C, C) :- atom(C) ; number(C).
simplify(_*0, 0) :- !.
simplify(0*_,0) :- !.
simplify((0+X), X) :- !.
simplify((X+0), X) :- !.
simplify(1*X,X) :- !.
simplify(X*1,X) :- !.
%simplify(X*Y+X*Z+B, X*(Y+Z)+B).
simplify(Y*X+Z*X+B, (Y+Z)*X+B).
simplify(A+Y*X+Z*X+B, A+(Y+Z)*X+B).
simplify(A+X*Y+X*Z+B, A+X*(Y+Z)+B).
simplify(X*Y, Y*X) :- number(Y), atom(X), !.
simplify(X+Y, C) :- number(X), number(Y), C #= X+Y.
simplify(X-Y, C) :- number(X), number(Y), C #= X-Y.
simplify(X*Y, C) :- number(X), number(Y), C #= X*Y.
simplify(X/Y, C) :- number(X), number(Y), C #= X/Y.
simplify(X^Y, C) :- number(X), number(Y), C #= X^Y. % pow2(X,Y,C).
simplify(X+Y, X1+Y1) :- simplify(X, X1), simplify(Y, Y1).
simplify(X*Y, X1*Y1) :- simplify(X, X1), simplify(Y, Y1).
simplify(X/Y, X1/Y1) :- simplify(X, X1), simplify(Y, Y1).
simplify(X-Y, X1-Y1) :- simplify(X, X1), simplify(Y, Y1).
