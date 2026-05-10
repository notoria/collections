:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(format)).
:- use_module(library(lists), [append/2, append/3, maplist/2, member/2]).
:- use_module(library(reif)).

:- use_module(lexer).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0, S].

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

% To avoid lterm vs term, store a term as: term(PL, PT, T)
% Example: term(1, 0, 1), term(1, 0, V), term(700, 700, X = a)

variable(Cs, _, _, _) :-
    var(Cs), !,
    throw(error(instantation_error, variable/4)).
variable("_", Vs, V, ["_"-V|Vs]) :- !.
variable(Cs, Vs, V, Vs) :-
    member(Cs-V, Vs), !.
variable(Cs, Vs, V, [Cs-V|Vs]) :-
    \+ member(Cs-_, Vs), !.

specifier_token(S, T) :-
    member(S, [xfy, yfx, xfx]),
    member(
        T,
        [
            variable(_), integer(_), float_number(_),
            open_ct, open, open_list, open_curly, name(_)
        ]
    ).
specifier_token(S, T) :-
    member(S, [fy, fx]),
    member(
        T,
        [
            variable(_), integer(_), float_number(_),
            open, open_list, open_curly, name(_)
        ]
    ).
specifier_token(S, T) :-
    member(S, [yf, xf]),
    member(T, [end, name(_), close, close_list, close_curly, comma, ht_sep]).

lookahead([T|_], Ts) :-
    member(T, Ts).

% Token: end.
% Token: variable(_), integer(_), float_number(_).
% Token: open_ct, open, close, open_list, close_list, open_curly, close_curly.
% Token: name(_), comma, ht_sep.
% Token: double_quoted_list(_).
follow(term, [end, name(_), close, close_list, close_curly, comma, ht_sep]).
follow(lterm, [name(_), close, close_list, close_curly, comma, ht_sep]).
follow(
    atom,
    [
        end, variable(_), integer(_), float_number(_), name(_), comma, ht_sep,
        open_ct, open, close, open_list, close_list, open_curly, close_curly
    ]
).
follow(arg, [close, comma, close_list, ht_sep]).
follow(arg_list, [close, comma]).
follow(items, [close_list]).
follow(op, [_]).

lookahead(NT) --> state(s([T|_], _, _)), { follow(NT, Ts), member(T, Ts) }.

% Number
rule(term) -->
    state(s(Ts, [integer(Cs)|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { number_chars(T, Cs) }.
rule(term) -->
    state(s(Ts, [float_number(Cs)|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { number_chars(T, Cs) }.
rule(term) -->
    state(s(Ts, [integer(Cs), name("-")|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { number_chars(T, [-|Cs]) }.
rule(term) -->
    state(
        s(Ts, [float_number(Cs), name("-")|Ss], Vs),
        s(Ts, [term(T, 0)|Ss], Vs)
    ),
    { number_chars(T, [-|Cs]) }.

rule(term) -->
    state(s(Ts, [atom(T)|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)),
    { \+ current_op(_, _, T) }.

rule(term) -->
    state(s(Ts, [variable(Cs)|Ss], Vs0), s(Ts, [term(T, 0)|Ss], Vs)),
    { variable(Cs, Vs0, T, Vs) }.

rule(term) -->
    state(
        s(Ts, [close, arg_list(As, []), open_ct, atom(A)|Ss], Vs),
        s(Ts, [term(T, 0)|Ss], Vs)
    ),
    { T =.. [A|As] }.

rule(term) -->
    state(s(Ts, [close, term(T, _), open|Ss], Vs), s(Ts, [term(T, 0)|Ss], Vs)).
rule(term) -->
    state(
        s(Ts, [close, term(T, _), open_ct|Ss], Vs),
        s(Ts, [term(T, 0)|Ss], Vs)
    ).

% List
rule(term) -->
    state(
        s(Ts, [close_list, items(T), open_list|Ss], Vs),
        s(Ts, [term(T, 0)|Ss], Vs)
    ).

rule(term) -->
    state(
        s(Ts, [close_curly, term(T, _), open_curly|Ss], Vs),
        s(Ts, [term({T}, 0)|Ss], Vs)
    ).

rule(term) -->
    state(s(Ts, [atom(A)|Ss], Vs), s(Ts, [term(A, 1201)|Ss], Vs)),
    { once(current_op(_, _, A)) }.

% Atom
rule(atom) -->
    state(s(Ts, [name(Cs)|Ss], Vs), s(Ts, [atom(A)|Ss], Vs)),
    { atom_chars(A, Cs) },
    { if_(A = (-),
        (   [T|_] = Ts,
            maplist(\=(T), [integer(_), float_number(_)])
        ),
        true
      )
    }.
    % { ( A = (-), !, [T|_] = Ts,
    %     maplist(\=(T), [integer(_), float_number(_)])
    %   ; true
    %   )
    % }.
rule(atom) -->
    state(s(Ts, [close_list, open_list|Ss], Vs), s(Ts, [atom([])|Ss], Vs)),
    {   lookahead(
            Ts,
            [
                end, name(_), comma, ht_sep,
                open_ct, close, close_list, close_curly
            ]
        )
    }.
rule(atom) -->
    state(s(Ts, [close_curly, open_curly|Ss], Vs), s(Ts, [atom({})|Ss], Vs)),
    {   lookahead(
            Ts,
            [
                end, name(_), comma, ht_sep,
                open_ct, close, close_list, close_curly
            ]
        )
    }.

% Arguments
rule(arg_list) -->
    state(
        s(Ts, [arg(A), comma, arg_list(As0, [A|As])|Ss], Vs),
        s(Ts, [arg_list(As0, As)|Ss], Vs)
    ).
rule(arg_list) -->
    state(s(Ts, [arg(A)|Ss], Vs), s(Ts, [arg_list([A|As], As)|Ss], Vs)).

% Argument
rule(arg) -->
    state(s(Ts, [atom(A)|Ss], Vs), s(Ts, [arg(A)|Ss], Vs)),
    { once(current_op(_, _, A)) }.
rule(arg) -->
    state(s(Ts, [term(T, P)|Ss], Vs), s(Ts, [arg(T)|Ss], Vs)),
    { P #< 1000 }.

% Items
rule(items) -->
    state(
        s(Ts, [items(As), comma, arg(A)|Ss], Vs),
        s(Ts, [items([A|As])|Ss], Vs)
    ).
rule(items) -->
    state(
        s(Ts, [arg(A1), ht_sep, arg(A0)|Ss], Vs),
        s(Ts, [items([A0|A1])|Ss], Vs)
    ).
rule(items) -->
    state(s(Ts, [arg(A)|Ss], Vs), s(Ts, [items([A])|Ss], Vs)).

rule(term) -->
    state(s(Ts, [lterm(T, P)|Ss], Vs), s(Ts, [term(T, P)|Ss], Vs)),
    { nonvar(P) }.

rule(term) -->
    state(
        s(Ts, [term(T1, P1), op(P, xfy, A), term(T0, P0)|Ss], Vs),
        s(Ts, [term(T, P)|Ss], Vs)
    ),
    { P0 #< P, P1 #=< P, T =.. [A, T0, T1] }.
rule(term) -->
    state(
        s(Ts, [term(T0, P0), op(P, fy, A)|Ss], Vs),
        s(Ts, [term(T, P)|Ss], Vs)
    ),
    { P0 #=< P, T =.. [A, T0] }.

rule(lterm) -->
    state(s(Ts, [term(T, P0)|Ss], Vs), s(Ts, [lterm(T, P)|Ss], Vs)),
    { nonvar(P0) },
    { P0 #< P, [P0, P] ins 0..1200 }.

rule(lterm) -->
    state(
        s(Ts, [term(T1, P1), op(P, xfx, A), term(T0, P0)|Ss], Vs),
        s(Ts, [lterm(T, P)|Ss], Vs)
    ),
    { P0 #< P, P1 #< P, T =.. [A, T0, T1] }.
rule(lterm) -->
    state(
        s(Ts, [term(T1, P1), op(P, yfx, A), lterm(T0, P0)|Ss], Vs),
        s(Ts, [lterm(T, P)|Ss], Vs)
    ),
    { P0 #=< P, P1 #< P, T =.. [A, T0, T1] }.

rule(lterm) -->
    state(
        s(Ts, [op(P, yf, A), term(T0, P0)|Ss], Vs),
        s(Ts, [lterm(T, P)|Ss], Vs)
    ),
    { P0 #=< P, T =.. [A, T0] }.
rule(lterm) -->
    state(
        s(Ts, [op(P, xf, A), term(T0, P0)|Ss], Vs),
        s(Ts, [lterm(T, P)|Ss], Vs)
    ),
    { P0 #< P, T =.. [A, T0] }.
rule(lterm) -->
    state(
        s(Ts, [term(T0, P0), op(P, fx, A)|Ss], Vs),
        s(Ts, [lterm(T, P)|Ss], Vs)
    ),
    { P0 #< P, T =.. [A, T0] }.

% Operators
rule(op) -->
    state(s(Ts, [comma|Ss], Vs), s(Ts, [op(1000, xfy, ',')|Ss], Vs)),
    { [T|_] = Ts, specifier_token(xfy, T) }.
rule(op) -->
    state(s(Ts, [atom(A)|Ss], Vs), s(Ts, [op(P, S, A)|Ss], Vs)),
    { current_op(P, S, A) },
    { [T|_] = Ts, specifier_token(S, T) }.


print --> state(s(Ts, Ss, _)), { format("~q ~q\n", [Ts, Ss]) }.

reduce -->
    { member(NT, [term, lterm, atom, arg, arg_list, items, op]) },
    lookahead(NT), rule(NT).
shift --> state(s([T|Ts], Ss, Vs), s(Ts, [T|Ss], Vs)), { dif(T, end) }.
% No more input and one element on the stack.
accept --> state(s([end], [term(_, _)], _)).

parse --> accept, !.
parse --> reduce, parse.
parse --> shift, parse.


parser(Cs, T, Vs) :-
    phrase(goal, [s(Cs, [], [])], [s([], [t(T, _)], Vs)]).

% First({T, L}) = {integer, float_number, name, variable, open, open_ct, open_list, open_curly}
% First(Atom) = {name, open_list, open_curly}
% First(Oyfx) = {name, comma}
% First({Oxfx, Oyfx, Oxf, Oyf, Ofx, Ofy}) = {name}
% First(Arg) = First(Term) U First(Atom)
% First(ArgList) = First(Arg)
% First(Item) = First(Arg)

% Follow({T, L}) =
% Follow(Arg) = {comma, close}

/*
    S --> .T end % 
    T --> .integer % end name comma
    T --> .float_number % end name comma
    T --> .name("-") integer % end name comma
    T --> .name("-") float_number % end name comma
    T --> .Atom % end name comma
        if atom isn't an operator then priority 0 else priority 1200 + 1
    T --> .variable % end name comma
    T --> .Atom open_ct ArgL close % end name comma
    T --> .open T close % end name comma
    T --> .open_ct T close % end name comma
    T --> .open_list I close_list % end name comma
    T --> .open_curly T close_curly % end name comma
    T --> .L % end name comma
        keep the same priority
    T --> .T Oxfy T % end name comma
        keep the same priority
    T --> .Ofy T % end name comma
        keep the same priority
    Atom --> .name % end open_ct variable integer float_number name comma open open_list open_curly
        if name("-") then the next token must not be integer or float_number
    Atom --> .open_list close_list % end name comma
    Atom --> .open_curly close_curly % end name comma
    L --> .T % end name comma
        priority of L must be bigger than the priority of T and smaller than 1200
    L --> .T Oxfx T % end name comma
    L --> .L Oyfx T % end name comma
    L --> .T Oyf % end name comma
    L --> .T Oxf % end name comma
    L --> .Ofx T % end name comma
    Ofy --> .Atom % variable integer float_number open open_list open_curly name
    Ofx --> .Atom % variable integer float_number open open_list open_curly name
*/

s0 --> shift(integer(_)), s_integer0, s1.
s0 --> shift(float_number(_)), s_float_number0, s1.
s0 --> shift(name("-")), shift(integer(_)), !, s_integer1, s1.
s0 --> shift(name("-")), shift(float_number(_)), !, s_float_number1, s1.
s0 --> shift(name(_)), s.
s0 --> shift(open), s.
s0 --> shift(open_ct), s.
s0 --> shift(open_list), s.
s0 --> shift(open_curly), s.

/*
    S --> T.end % 
    T --> T.Oxfy T % end name comma
        keep the same priority
    L --> T. % end name comma
        priority of L must be bigger than the priority of T and smaller than 1200
    L --> T.Oxfx T % end name comma
    L --> T.Oyf % end name comma
    L --> T.Oxf % end name comma
    Oxfy --> .Atom % integer float_number name variable open open_ct open_list open_curly
    Oxfx --> .Atom % integer float_number name variable open open_ct open_list open_curly
    Oxf --> .Atom % end name comma
    Oyf --> .Atom % end name comma
    Atom --> .name % end name comma integer float_number variable open open_ct open_list open_curly
*/
s1 --> accept.
s1 --> shift(name(_)), s_atom, s_op, s.
s1 --> shift(comma), s_op, s.

/*
    T --> integer. % end
*/
s_integer0 --> lookahead0(end), r(1).

/*
    T --> float_number. % end
*/
s_float_number0 --> lookahead0(end), r(2).

/*
    T --> open.T close % end
    T --> .integer % close
    T --> .float_number % close
    T --> .name("-") integer % close
    T --> .name("-") float_number % close
    T --> .Atom % close
        if atom isn't an operator then priority 0 else priority 1200 + 1
    T --> .variable % close
    T --> .Atom open_ct ArgL close % close
    T --> .open T close % close
    T --> .open_ct T close % close
    T --> .open_list I close_list % close
    T --> .open_curly T close_curly % close
    T --> .L % close
        keep the same priority
    T --> .T Oxfy T % close
        keep the same priority
    T --> .Ofy T % close
        keep the same priority
    Atom --> .name % close open_ct variable integer float_number name open open_list open_curly
        if name("-") then the next token must not be integer or float_number
    Atom --> .open_list close_list % close open_ct
    Atom --> .open_curly close_curly % close open_ct
    L --> .T % close
        priority of L must be bigger than the priority of T and smaller than 1200
    L --> .T Oxfx T % close
    L --> .L Oyfx T % close
    L --> .T Oyf % close
    L --> .T Oxf % close
    L --> .Ofx T % close
    Ofy --> .Atom % variable integer float_number open open_list open_curly name
    Ofx --> .Atom % variable integer float_number open open_list open_curly name
*/
s_open --> shift(integer(_)).
s_open --> shift(float_number(_)).
s_open --> shift(name(_)).
s_open --> shift(open), s_open, s_close.
s_open --> shift(open_list).
s_open --> shift(open_curly).


lookahead0(T) --> state(s([T|_], _, _)).

shift(T) --> state(s([T|Ts], Ss, Vs), s(Ts, [T|Ss], Vs)).
