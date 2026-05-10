:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(format)).
:- use_module(library(lists), [append/2, append/3, member/2]).

:- use_module(lexer).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0, S].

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

            | atom(0), open ct, arg list, close

            | open, term(P), close // P <= 1201
            | open ct, term(P), close // P <= 1201

            | open list, items, close list
            | open curly, term(P), close curly // P <= 1201

    term(1201) = atom(P) ; // if the atom is an operator, P > 0

    atom(P) = name // if the atom is an operator
    atom(0) = name // if the atom is not an operator
         | open list, close list
         | open curly, close curly ;

    arg list = arg, { comma, arg list } ;
    // arg list = arg list, comma, arg
    //          | arg ;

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

variable(Cs, _, _, _) :-
    var(Cs), !,
    throw(error(instantation_error, variable/4)).
variable("_", Vs, V, ["_"-V|Vs]) :- !.
variable(Cs, Vs, V, Vs) :-
    member(Cs-V, Vs), !.
variable(Cs, Vs, V, [Cs-V|Vs]) :-
    \+ member(Cs-_, Vs), !.

specifier_token(S, T) :-
    member(S, [xfy, yfx, xfx, fy, fx]),
    member(T, [variable(_), integer(_), float_number(_), open, open_list, open_curly, name(_)]).
specifier_token(S, T) :-
    member(S, [yf, xf]),
    member(T, [end, name(_), close, close_list, close_curly, comma, ht_sep]).

atom_token(A, _) :-
    dif(A, -).
atom_token(-, T) :-
    member(T, [integer(_), float_number(_)]), !,
    false.
atom_token(-, _).

lookahead([T|_], Ts) :-
    member(T, Ts).

% Token: end.
% Token: variable(_), integer(_), float_number(_).
% Token: open_ct, open, close, open_list, close_list, open_curly, close_curly.
% Token: name(_), comma, ht_sep.
% Token: double_quoted_list.
nonterminal_tokens(T, [end, name(_), close, close_list, close_curly, comma, ht_sep]) :-
    member(T, [term, lterm]).
nonterminal(atom, [end, variable(_), integer(_), float_number(_), name(_), open_ct, open, close, open_list, close_list, open_curly, close_curly, comma, ht_sep]).
nonterminal(arg, [close, close_list, comma, ht_sep]).
nonterminal(arg_list, [close, comma]).
nonterminal(items, [close_list]).
% nonterminal(op, _).


% Number
reduce --> state(s(Ts, [integer(Cs)|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { number_chars(T, Cs) },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [float_number(Cs)|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { number_chars(T, Cs) },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [integer(Cs), name("-")|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { number_chars(T, [-|Cs]) },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [float_number(Cs), name("-")|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { number_chars(T, [-|Cs]) },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [atom(T)|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { \+ current_op(_, _, T) },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [variable(Cs)|Ss], Vs0), s(Ts, [term(T, 0)|Ss], Vs)),
    { variable(Cs, Vs0, T, Vs) },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [close, arg_list(As, []), open_ct, atom(A)|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { T =.. [A|As] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [close, term(T, _), open|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [close, term(T, _), open_ct|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

% List
reduce --> state(s(Ts, [close_list, items(T), open_list|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [close_curly, term(T, _), open_curly|Ss], Vs), s(Ts, [term({T}, 0)|Ss], Vs)),
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [atom(A)|Ss], Vs), s(Ts, [term(A, 1201)|Ss], Vs)),
    { once(current_op(_, _, A)), lookahead(Ts, [end, close, close_list, close_curly, comma, ht_sep]) }.

% Atom
reduce --> state(s(Ts, [name(Cs)|Ss], Vs), s(Ts, [atom(A)|Ss], Vs)),
    { atom_chars(A, Cs) },
    { lookahead(Ts, [end, variable(_), integer(_), float_number(_), name(_), open_ct, open, close, open_list, close_list, open_curly, close_curly, comma, ht_sep]) },
    { ( A = (-), [T|_] = Ts, member(T, [integer(_), float_number(_)]), !, false ; true ) }.
reduce --> state(s(Ts, [close_list, open_list|Ss], Vs), s(Ts, [atom([])|Ss], Vs)),
    { lookahead(Ts, [end, name(_), open_ct, close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [close_curly, open_curly|Ss], Vs), s(Ts, [atom({})|Ss], Vs)),
    { lookahead(Ts, [end, name(_), open_ct, close, close_list, close_curly, comma, ht_sep]) }.

% Arguments
reduce --> state(s(Ts, [arg(A), comma, arg_list(As0, [A|As])|Ss], Vs), s(Ts, [arg_list(As0, As)|Ss], Vs)),
    { lookahead(Ts, [close, comma]) }.
reduce --> state(s(Ts, [arg(A)|Ss], Vs), s(Ts, [arg_list([A|As], As)|Ss], Vs)),
    { lookahead(Ts, [close, comma]) }.

% Argument
reduce --> state(s(Ts, [atom(A)|Ss], Vs), s(Ts, [arg(A)|Ss], Vs)),
    { once(current_op(_, _, A)) },
    { lookahead(Ts, [close, close_list, comma, ht_sep]) }.
reduce --> state(s(Ts, [term(T, P)|Ss], Vs), s(Ts, [arg(T)|Ss], Vs)),
    { P #< 1000 },
    { lookahead(Ts, [close, close_list, comma, ht_sep]) }.

% Items
reduce --> state(s(Ts, [items(As), comma, arg(A)|Ss], Vs), s(Ts, [items([A|As])|Ss], Vs)),
    { lookahead(Ts, [close_list]) }.
reduce --> state(s(Ts, [arg(A1), ht_sep, arg(A0)|Ss], Vs), s(Ts, [items([A0|A1])|Ss], Vs)),
    { lookahead(Ts, [close_list]) }.
reduce --> state(s(Ts, [arg(A)|Ss], Vs), s(Ts, [items([A])|Ss], Vs)),
    { lookahead(Ts, [close_list]) }.

reduce --> state(s(Ts, [lterm(T, P)|Ss], Vs), s(Ts, [term(T, P)|Ss], Vs)),
    { nonvar(P) }.

reduce --> state(s(Ts, [term(T1, P1), op(P, xfy, A), term(T0, P0)|Ss], Vs), s(Ts, [term(T, P)|Ss], Vs)),
    { P0 #< P, P1 #=< P, T =.. [A, T0, T1] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [term(T0, P0), op(P, fy, A)|Ss], Vs), s(Ts, [term(T, P)|Ss], Vs)),
    { P0 #=< P, T =.. [A, T0] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }. % CONDITION

reduce --> state(s(Ts, [term(T, P0)|Ss], Vs), s(Ts, [lterm(T, P)|Ss], Vs)),
    { nonvar(P0) },
    { P0 #< P, [P0, P] ins 0..1200 },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [term(T1, P1), op(P, xfx, A), term(T0, P0)|Ss], Vs), s(Ts, [lterm(T, P)|Ss], Vs)),
    { P0 #< P, P1 #< P, T =.. [A, T0, T1] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [term(T1, P1), op(P, yfx, A), lterm(T0, P0)|Ss], Vs), s(Ts, [lterm(T, P)|Ss], Vs)),
    { P0 #=< P, P1 #< P, T =.. [A, T0, T1] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.

reduce --> state(s(Ts, [op(P, yf, A), term(T0, P0)|Ss], Vs), s(Ts, [lterm(T, P)|Ss], Vs)),
    { P0 #=< P, T =.. [A, T0] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [op(P, xf, A), term(T0, P0)|Ss], Vs), s(Ts, [lterm(T, P)|Ss], Vs)),
    { P0 #< P, T =.. [A, T0] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }.
reduce --> state(s(Ts, [term(T0, P0), op(P, fx, A)|Ss], Vs), s(Ts, [lterm(T, P)|Ss], Vs)),
    { P0 #< P, T =.. [A, T0] },
    { lookahead(Ts, [end, name(_), close, close_list, close_curly, comma, ht_sep]) }. % CONDITION

% Operators
reduce --> state(s(Ts, [comma|Ss], Vs), s(Ts, [op(1000, xfy, ',')|Ss], Vs)),
    { [T|_] = Ts, specifier_token(xfy, T) }.
reduce --> state(s(Ts, [atom(A)|Ss], Vs), s(Ts, [op(P, S, A)|Ss], Vs)),
    { once(current_op(P, S, A)) },
    { [T|_] = Ts, specifier_token(S, T), atom_token(A, T) }.

% reduce --> { member(NT, [term, lterm, atom, arg, arg_list, items, op]) }, lookahead(NT), rule(NT).

shift --> state(s([T|Ts], Ss, Vs), s(Ts, [T|Ss], Vs)), { dif(T, end) }.

% No more input and one element on the stack.
accept --> state(s([end], [term(_, _)], _)).

print --> state(s(Ts, Ss, _)), { format("~q ~q\n", [Ts, Ss]) }.

parse --> print, accept, !.
parse --> reduce, parse.
parse --> shift, parse.


parser(Cs, T, Vs) :-
    phrase(goal, [s(Cs, [], [])], [s([], [t(T, _)], Vs)]).
