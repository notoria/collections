% :- use_module(library(debug)).
% :- use_module(library(dcgs)).


% `*` --> [].

% `$//0` : accept and no token remains.
% `t//1` : terminal.

start --> term(_), $ .

term(0) --> t(integer).
term(0) --> t(name("-")), t(integer).
term(0) --> t(float_number).
term(0) --> t(name("-")), t(float_number).
term(0) --> variable.
term(0) --> atom(0).
term(0) --> atom(_), t(open_ct), arg_list, t(close).
term(0) --> t(open_ct), term(P), t(close), { P =< 1201 }.
term(0) --> t(open), term(P), t(close), { P =< 1201 }.
term(0) --> t(open_list), items, t(close_list).
term(0) --> t(open_curly), term(P), t(close_curly), { P =< 1201 }.

term(1201) --> atom(P), { P > 0 }.

term(P) --> lterm(P).
term(P) --> term(P0), op(P, xfy, A), term(P1), { P0 < P, P1 =< P }.
term(P) --> op(P, fy, A), term(P0), { P0 =< P }. % CONDITION.

lterm(P) --> term(P0), { P is P0 + 1 }.
lterm(P) --> term(P0), op(P, xfx, A), term(P1), { P0 < P, P1 < P }.
lterm(P) --> lterm(P0), op(P, yfx, A), term(P1), { P0 =< P, P1 < P }.
lterm(P) --> lterm(P0), op(P, yf, A), { P0 =< P }.
lterm(P) --> term(P0), op(P, xf, A), { P0 < P }.
lterm(P) --> op(P, fx, A), term(P0), { P0 < P }. % CONDITION.

atom(P) --> t(name(Cs)),
    { atom_chars(A, Cs), (current_op(P, _, A), ! ; P = 0) }.
atom(0) --> t(open_list), t(close_list).
atom(0) --> t(open_curly), t(close_curly).

% arg_list --> arg_head, (t(comma), arg_list|[]).
arg_list --> arg_head, t(comma), arg_list.
arg_list --> arg_head.

arg_head --> atom(P), { P > 0 }.
arg_head --> term(P), { P < 1000 }.

op(1000, xfy, ',') --> t(comma).
op(P, S, A) --> t(name(Cs)), { atom_chars(A, Cs), current_op(P, S, A) }.

% items --> arg_head, (t(ht_sep), arg_head|t(comma), items|[]).
items --> arg_head, t(comma), items.
items --> arg_head, t(ht_sep), arg_head.
items --> arg_head.
