% :- use_module(library(debug)).
% :- use_module(library(dcgs)).


% `*` --> [].

% `$//0` : accept and no token remains.
% `t//1` : terminal.

start --> term(_), $ .

% term(0) --> variable.
term(0) --> atom(0).

term(1201) --> atom(P), { P > 0 }.

term(P) --> lterm(P).
term(P) --> term(P0), op(P, xfy, A), term(P1), { P0 < P, P1 =< P }.

lterm(P) --> term(P0), { P is P0 + 1 }.
lterm(P) --> term(P0), op(P, xfx, A), term(P1), { P0 < P, P1 < P }.
lterm(P) --> lterm(P0), op(P, yfx, A), term(P1), { P0 =< P, P1 < P }.

atom(P) --> t(name(Cs)),
    { atom_chars(A, Cs), (current_op(P, _, A), ! ; P = 0) }.

% op(1000, xfy, ',') --> t(comma).
op(P, S, A) --> t(name(Cs)), { atom_chars(A, Cs), current_op(P, S, A) }.
