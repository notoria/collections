% :- use_module(library(debug)).
% :- use_module(library(dcgs)).


% `*` --> [].

% `$//0` : accept and no token remains.
% `t//1` : terminal.

start --> term, [end].

term --> [integer(_)].
term --> [name("-")], [integer(_)].
term --> [float_number(_)].
term --> [name("-")], [float_number(_)].
term --> [variable(_)].
term --> atom.
term --> atom, [open_ct], arg_list, [close].
term --> [open_ct], term, [close].
term --> [open], term, [close].
term --> [open_list], items, [close_list].
term --> [open_curly], term, [close_curly].

% term --> atom(P), { P > 0 }.

term --> lterm.
term --> term, op(xfy), term.
term --> op(fy), term. % CONDITION.

lterm --> term.
lterm --> term, op(xfx), term.
lterm --> lterm, op(yfx), term.
lterm --> lterm, op(yf).
lterm --> term, op(xf).
lterm --> op(fx), term. % CONDITION.

% atom, [T] --> [name(_), T], { Cs = "-" }, !, { T \= integer(_), T \= float_number(_) }.
atom --> [name(_)]. % 21
atom --> [open_list], [close_list].
atom --> [open_curly], [close_curly].

arg_list --> arg_list, [comma], arg.
arg_list --> arg.

arg --> atom. % { once(current_op(_, _, A)) }.
arg --> term.

op(xfy) --> [comma].
op(xfy) --> [name(_)].
op(xfx) --> [name(_)].
op(yfx) --> [name(_)].
op(xf) --> [name(_)].
op(yf) --> [name(_)].
op(fy) --> [name(_)].
op(fx) --> [name(_)].
% op(fy), [T] --> [name(_), T], { T \= open_ct }.
% op(fx), [T] --> [name(_), T], { T \= open_ct }.

items --> arg, [comma], items.
items --> arg, [ht_sep], arg.
items --> arg.
