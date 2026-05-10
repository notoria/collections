follow(term) --> [end, close, close_list, close_curly, name(_), comma].
follow(lterm) --> [end, close, close_list, close_curly, name(_), comma].
follow(atom) --> [open_ct], follow(op(_)), follow(term).
follow(op(_)) --> follow(term), [end]. % comma can not follow comma.
follow(arg_list) --> [comma, close].
follow(arg) -->
    [comma, close], % arg_list case.
    [comma, close_list, ht_sep]. % items case.
follow(items) --> [close_list].


first(term) -->
    [integer(_), float_number(_), name(_), variable(_)],
    [open, open_ct, open_list, open_curly].
first(lterm) -->
    [integer(_), float_number(_), name(_), variable(_)],
    [open, open_ct, open_list, open_curly].

first(atom) --> [name(_), open_list, open_curly].

first(op(xfy)) --> [name(_), comma].
first(op(fy)) --> [name(_)].
first(op(xfx)) --> [name(_)].
first(op(yfx)) --> [name(_)].
first(op(fx)) --> [name(_)].
first(op(xf)) --> [name(_)].
first(op(yf)) --> [name(_)].

first(arg) --> first(term), first(atom).
first(arg_list) --> first(arg).
first(item) --> first(arg).


start --> @, term, [end].
    term --> @, ...|[end].


term --> @, [integer(_)].
term --> @, [name("-"), integer(_)].
term --> @, [float_number(_)].
term --> @, [name("-"), float_number(_)].
term --> @, [variable(_)].


term --> @, atom|[end|_].
    atom --> @, [name(_)]|[end|_]. % if Cs = "-" in name(Cs) then lookahead must not be integer(_) or float_number(_).
    atom --> @, [open_list, close_list]|[end|_].
    atom --> @, [open_curly, close_curly]|[end|_].


term --> @, atom, [open_ct], arg_list, [close]|[end|_].
    atom --> @, [name(_)]|[open_ct].
    atom --> @, [open_list, close_list]|[open_ct].
    atom --> @, [open_curly, close_curly]|[open_ct].
term --> atom, [open_ct], @, arg_list, [close]|[end|_].
    arg_list --> @, arg_list, [comma], arg|[comma, close].
        arg --> @, atom|[comma, close]. % { once(current_op(_, _, A)) }.
        arg --> @, term|[comma, close].
            atom --> @, [name(_)]|[comma, close].
            term --> @, ...|[comma, close].
    arg_list --> arg_list, [comma], @, arg|[comma, close].
    arg_list --> @, arg|[comma, close].
        arg --> @, atom|[comma, close]. % { once(current_op(_, _, A)) }.
        arg --> @, term|[comma, close].
            atom --> @, [name(_)]|[comma, close].
            term --> @, ...|[close].


term --> [open_ct], @, term, [close]|[end|_]
    term --> @, ...|[close].


term --> [open], @, term, [close]|[end|_].
    term --> @, ...|[close].


term --> [open_list], @, items, [close_list].
    items --> @, arg, [comma], items|[close_list]
    items --> @, arg, [ht_sep], arg|[close_list].
        arg --> @, atom|[ht_sep]. % { once(current_op(_, _, A)) }.
        arg --> @, term|[ht_sep].
            atom --> @, [name(_)]|[ht_sep].
            term --> @, ...|[ht_sep].
    items --> @, arg|[close_list].
        arg --> @, atom|[close_list]. % { once(current_op(_, _, A)) }.
        arg --> @, term|[close_list].
            atom --> @, [name(_)]|[close_list].
            term --> @, ...|[close_list].

term --> [open_curly], @, term, [close_curly]|[end|_].
    term --> @, ...|[close_curly].

term --> @, lterm|[end|_].
    lterm --> @, ...|[end|_].


term --> @, term, op(xfy), term|[end|_].
    term --> @, ...|[name(_), comma].
term --> term, @, op(xfy), term|[end|_].
    op(xfy) --> @, atom|[_|_]. % No end token.
        atom --> @, [name(_)]|[_|_].
    op(xfy) --> @, [comma]|[_|_]. % No end token.
term --> term, op(xfy), @, term|[end|_].
    term --> @, ...|[end|_].
term --> @, op(fy), term|[end|_].
    op(fy) --> @, atom|[_|_]. % lookahead must not be open_ct
        atom --> @, [name(_)]|[_|_].
term --> op(fy), @, term|[end|_].
    term --> @, ...|[end|_].


lterm --> @, term|[end|_].
    term --> @, ...|[end|_].


lterm --> @, term, op(xfx), term|[end|_].
    term --> @, ...|[name(_)].
lterm --> term, @, op(xfx), term|[end|_].
    op(xfx) --> @, atom|[_|_]. % No end token.
        atom --> @, [name(_)]|[_|_].
lterm --> term, op(xfx), @, term|[end|_].
    term --> @, ...|[end|_].


lterm --> @, lterm, op(yfx), term|[end|_].
    lterm --> @, ...|[name(_)].
lterm --> lterm, @, op(yfx), term|[end|_].
    op(yfx) --> @, atom|[_|_]. % No end token.
        atom --> @, [name(_)]|[_|_].
lterm --> lterm, op(yfx), @, term|[end|_].
    lterm --> @, ...|[end|_].


lterm --> @, lterm, op(yf)|[end|_].
    lterm --> @, ...|[name(_)].
lterm --> lterm, @, op(yf)|[end|_].
    op(yf) --> @, atom|[end|_].
        atom --> @, [name(_)]|[end|_].


lterm --> @, term, op(xf)|[end|_].
    term --> @, ...|[name(_)].
lterm --> term, @, op(xf)|[end|_].
    op(xf) --> @, atom|[end|_].
        atom --> @, [name(_)]|[end|_].


lterm --> @, op(fx), term|[end|_].
    op(fx) --> @, atom|[_|_]. % lookahead must not be open_ct
        atom --> @, [name(_)]|[_|_].
lterm --> op(fx), @, term|[end|_].
    term --> @, ...|[end|_].
