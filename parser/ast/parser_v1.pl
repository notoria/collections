:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists), [append/2, append/3, member/2]).

:- use_module(lexer).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

/*
    term 1200 = term 1199
             | ":-", term 1199
             | term 1199, ":-", term 1199 ;

    term 500 = term 500, "-", term 499 ;

    term 200 = "-", term 200 ;

    term 1199 = term 0 ;

    term 0 = name
          | (integer | float_number)
          | "-", (integer | float_number) ;

*/

/*
    term(0) = integer
            | float number
            | name("-"), integer
            | name("-"), float number
            | atom(0) // if the atom is not an operator

            | variable

            | atom, open ct, arg list, close

            | open, term(P), close // P <= 1201
            | open ct, term(P), close // P <= 1201

            | open list, items, close list
            | open curly, term(P), close curly // P <= 1201

    term(1201) = atom(P) ; // if the atom is an operator, P > 0

    atom = name // if the atom is not an operator
         | open list, close list
         | open curly, close curly ;

    arg list = arg, { comma, arg list } ;

    arg = atom // if the atom is an operator
        | term(P) ; // if P < 1000

    term(P) = lterm(P)
            // xfy
            | term(A), op(P), term(B) // A < P, B <= P
            // fy
            | op(P), term(A) // A <= P, CONDITION

    lterm(P + 1) = term(P)

             // xfx
    lterm(P) = term(A), op(P), term(B) // A < P, B < P
             // yfx
             | lterm(A), op(P), term(B) // A <= P, B < P

             // yf
             | lterm(A), op(P) // A <= P
             // xf
             | term(A), op(P) // A < P
             // fx
             | op(P), term(A) // A < P, CONDITION

    op(1000) = comma ;

    op(P) = atom ;

    items =  arg, [ ht sep, arg | comma, items ] ;
    // items = arg, comma, items
    //       | arg, ht sep, arg
    //       | arg ;
*/


parse(Cs, T, Vs) :-
    phrase(goal, [s(Cs, [], [])], [s([], [t(T, _)], Vs)]).

goal --> term, accept.

print --> state(s(Ls, Ts, _)), { format("~q ~q\n", [Ls, Ts]) }.
push_t(T) --> state(s(Ls, Ts, Vs), s(Ls, [T|Ts], Vs)).

% No more input and one element on the stack.
accept --> state(s([], [_])).

integer -->
    state(s([integer(Cs)|Ls], Ts, Vs), s(Ls, [t(N, 0)|Ts], Vs)),
    { number_chars(N, Cs) }.


float_number -->
    state(s([float_number(Cs)|Ls], Ts, Vs), s(Ls, [t(N, 0)|Ts], Vs)),
    { number_chars(N, Cs) }.

neg_sign --> state(s([name("-")|Ls], Ts, Vs), s(Ls, Ts, Vs)).

atom(P0) --> state(s([name(Cs)|Ls], Ts, Vs), s(Ls, [t(A, P)|Ts], Vs)), !,
    % TODO:
    { atom_chars(A, Cs), ( current_op(P0, _, A), !, P = 1201 ; P0 = 0, P = P0) }.
atom(0) --> open_list, close_list, push_t(t([], 0)), !.
atom(0) --> open_curly, close_curly, push_t(t({}, 0)), !.

variable --> state(S0, S),
    {   s([variable(Cs)|Ls], Ts, Vs0) = S0,
        (   Cs = "_" ->
            Vs = Vs0
        ;   member(Cs-V, Vs0) ->
            Vs = Vs0
        ;   Vs = [Cs-V|Vs]
        ),
        S = s(Ls, [t(V, 0)|Ts], Vs)
    }.

open_ct --> state(s([open_ct|Ls], Ts, Vs), s(Ls, Ts, Vs)).
open --> state(s([open|Ls], Ts, Vs), s(Ls, Ts, Vs)).
close --> state(s([close|Ls], Ts, Vs), s(Ls, Ts, Vs)).

open_list --> state(s([open_list|Ls], Ts, Vs), s(Ls, Ts, Vs)).
close_list --> state(s([close_list|Ls], Ts, Vs), s(Ls, Ts, Vs)).

open_curly --> state(s([open_curly|Ls], Ts, Vs), s(Ls, Ts, Vs)).
close_curly --> state(s([close_curly|Ls], Ts, Vs), s(Ls, Ts, Vs)).

comma --> state(s([comma|Ls], Ts, Vs), s(Ls, Ts, Vs)).
ht_sep --> state(s([ht_sep|Ls], Ts, Vs), s(Ls, Ts, Vs)).

first_arg_list_close --> arg_head,
    state(s(Ls, [t(T, _)|Ts], Vs), s(Ls, [a([T|As], As)|Ts], Vs)),
    arg_cc.

% arg_list = * arg 
arg_list_close -->
    arg_head,
    state(s(Ls, [t(T, _), a(As0, As1)|Ts], Vs), s(Ls, [a(As0, As)|Ts], Vs)),
    { As1 = [T|As] },
    arg_cc.

arg_head --> atom(P), { P > 0 }, !.
arg_head --> term, state(s(_, [t(_, P)|_], _)), { P < 1000 }, !.

% arg_list = arg * comma arg_list
arg_cc --> comma, !, arg_list_close.
% arg_list = arg * close
arg_cc -->
    close,
    state(s(Ls, [a(As, []), t(A, _)|Ts], Vs), s(Ls, [t(T, 0)|Ts], Vs)),
    { T =.. [A|As] }.

% items = open_list * close_list
first_items --> close_list, push_t(t([], 0)), !.
% items = open_list * arg_head 
first_items --> arg_head,
    state(s(Ls, [t(T, _)|Ts], Vs), s(Ls, [l([T|As], As)|Ts], Vs)),
    items_hcc.

% items_hc = * close_list
items_hcc --> close_list, !,
    state(s(Ls, [l(T, [])|Ts], Vs), s(Ls, [t(T, 0)|Ts], Vs)).
% items_hc = * ht_sep arg_head close_list
items_hcc --> ht_sep, !, items_hs.
% items_hc = * comma items
items_hcc -->
    comma, !,
    arg_head,
    state(s(Ls, [t(T0, _), l(T, [T0|Ms])|Ts], Vs), s(Ls, [l(T, Ms)|Ts], Vs)),
    items_hcc.

% items = ht_sep * arg_head close_list
items_hs --> arg_head,
    state(s(Ls, [t(T0, _), l(T, T0)|Ts], Vs), s(Ls, [t(T, 0)|Ts], Vs)),
    close_list.

op_(A, S, P) -->
    % state(s([name(Cs)|Ls], Ts, Vs), s(Ls, [t(A, P)|Ts], Vs)), !,
    state(s([name(Cs)|Ls], Ts, Vs), s(Ls, Ts, Vs)), !,
    { atom_chars(A, Cs), current_op(P, S, A) }.
op_(',', xfy, 1000) -->
    % state(s([comma|Ls], Ts, Vs), s(Ls, [t(',', 1000)|Ts], Vs)), !.
    state(s([comma|Ls], Ts, Vs), s(Ls, Ts, Vs)), !.

% term = * integer
term --> integer, !.
% term = * float_number
term --> float_number, !.
% term = * neg_sign, ( integer | float_number )
term -->
    neg_sign,
    % Look-ahead.
    (integer|float_number), !,
    % Negate.
    state(s(Ls, [t(T0, P)|Ts], Vs), s(Ls, [t(T, P)|Ts], Vs)),
    { T is -T0 }.
% term = * atom * open_ct arg_list close
term -->
    atom(_),
    % Look-ahead.
    open_ct, !,
    first_arg_list_close.
% term = * atom
term --> atom(_), !.
% term = * variable
term --> variable, !.
% term = * open term close
term -->
    open, !,
    term,
    state(s(Ls, [t(T, _)|Ts], Vs), s(Ls, [t(T, 0)|Ts], Vs)),
    close.
% term = * open_ct term close
term -->
    open_ct, !,
    term,
    state(s(Ls, [t(T, _)|Ts], Vs), s(Ls, [t(T, 0)|Ts], Vs)),
    close.
% term = * open_list items close_list
term --> open_list, !, first_items.
% term = * open_curly term close_curly
term --> open_curly, !, term, close_curly.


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

/*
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
% */
