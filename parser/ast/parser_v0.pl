:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
% :- use_module(library(dif)).
:- use_module(library(lists), [append/2, append/3, member/2]).

:- use_module(lexer).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Atomic terms.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term(t(a(N), 0)) --> [integer(Cs)],
    { number_chars(N, Cs) }.
term(t(a(N), 0)) --> [float_number(Cs)],
    { number_chars(N, Cs) }.
term(t(a(N), 0)) --> [name("-"), integer(Cs)],
    { number_chars(N, ['-'|Cs]) }.
term(t(a(N), 0)) --> [name("-"), float_number(Cs)],
    { number_chars(N, ['-'|Cs]) }.

term(t(a(A), 1201)) --> atom(A), { current_op(_, _, A) }.
term(t(a(A), 0)) --> atom(A).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Variables.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term(t(v(V), 0)) --> [variable(V)].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compound terms - functional notation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term(t(c(C), 0)) -->
    atom(A), [open_ct], arg_list(As), [close], { C =.. [A|As] }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compound terms - operator notation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */
% Operator notation doesn't work.

% term(_) --> { false }.

% Operand.
% term(T) --> lterm(T).

term(t(T, 0)) --> [open], term(t(T, P)), [close], { P =< 1201 }.
term(t(T, 0)) --> [open_ct], term(t(T, P)), [close], { P =< 1201 }.

% Operantors as functors.
term(t(c(C), P)) --> term(t(A, P0)), op(F, P, xfy), term(t(B, P1)),
    {   P0 < P,
        P1 =< P,
        C =.. [F, A, B]
    }.

term(_) --> op(-, _, fy), ([integer(_)] | [float_number(_)]), !, { false }.
term(t(c(C), P)) --> op(F, P, fy), term(t(A, P0)),
    {   P0 =< P,
        % TODO
        C =.. [F, A]
    }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compound terms - list notation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term(t(c(Cs), 0)) --> [open_list], items(Cs), [close_list].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compound terms - curly bracketed term.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term(t(c({T}), 0)) --> [open_curly], term(t(T, P)), [close_curly],
    { P =< 1201 }.
% term(t(c({T}), 0)) --> [open_curly], term(t(T0, P)), [close_curly],
%     { P =< 1201, T0 =.. [_, T] }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Terms - double quoted list notation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term(_) --> { false }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    LTerms.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */
term(T) --> lterm(T).

lterm(t(c(C), P)) --> term(t(A, P0)), op(F, P, xfx), term(t(B, P1)),
    {   P0 < P,
        P1 < P,
        C =.. [F, A, B]
    }.
lterm(t(c(C), P)) --> lterm(t(A, P0)), op(F, P, yfx), term(t(B, P1)),
    {   P0 =< P,
        P1 < P,
        C =.. [F, A, B]
    }.

lterm(t(c(C), P)) --> lterm(t(A, P0)), op(F, P, yf),
    {   P0 =< P,
        C =.. [F, A]
    }.
lterm(t(c(C), P)) --> term(t(A, P0)), op(F, P, xf),
    {   P0 < P,
        C =.. [F, A]
    }.

lterm(_) --> op(-, _, fx), ([integer(_)] | [float_number(_)]), !, { false }.
lterm(t(c(C), P)) --> op(F, P, fx), term(t(A, P0)),
    {   P0 < P,
        % TODO
        C =.. [F, A]
    }.
lterm(t(T, P)) -->
    term(t(T, P0)),
    % seq([S|Ss]),
    % phrase(term(t(T, P0)), [S|Ss]),
    % { phrase(term(t(T, P0)), [S|Ss]) },
    { P is P0 + 1 }.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Second part.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

atom(A) --> [name(Cs)], { atom_chars(A, Cs) }, !.
atom([]) --> [open_list, clost_list].
atom({}) --> [open_curly, clost_curly].

arg_list([A]) --> arg_(A).
arg_list([A|As]) --> arg_(A), [comma], arg_list(As).

arg_(a(A)) --> atom(A), { current_op(_, _, A) }.
arg_(T) --> term(t(T, P)), { P < 1000 }.
% arg_(A) --> atom(A), { current_op(_, _, A) }, !.
% arg_(T) --> term(t(T0, P)), { P < 1000, T0 =.. [_, T] }.

op(',', 1000, xfy) --> ([name(",")] | [comma]), !.
op(',', _, _) --> ([name(",")] | [comma]), !, { false }.
op(A, P, S) --> atom(A), { current_op(P, S, A) }.

items(.(C, Cs)) --> arg_(C), [comma], items(Cs), !.
items(.(C0, C)) --> arg_(C0), [ht_sep], arg_(C), !.
items(.(C, [])) --> arg_(C).
