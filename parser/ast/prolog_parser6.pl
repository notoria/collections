:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pairs), [pairs_keys_values/3]).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

print --> state(s(Ts, Ss, CsVs)), { format("~q ~q ~q\n", [Ts, Ss, CsVs]) }.
print(Cs) -->
    state(s(Ts, Ss, CsVs)),
    { format("~s ~q ~q ~q\n", [Cs, Ts, Ss, CsVs]) }.


% term_type: atom, number, variable, compound, open, open_ct, open_list, open_curly.
% ex_specifier: term(right), term(left), delimiter, xfx, xfy, yfx, fx, fy, yf, xf.
%
% term_type priority ex_specifier term

validate(xfx, P, _, P0, P1) :-
    P0 < P, P1 < P.
validate(yfx, P, _, P0, P1) :-
    P0 < P, P1 < P.
validate(yfx, P, left, P0, P1) :-
    P0 = P, P1 < P.
validate(xfy, P, _, P0, P1) :-
    P0 < P, P1 =< P.

validate(yf, P, _, P0) :-
    P0 < P.
validate(yf, P, left, P0) :-
    P0 = P.
validate(xf, P, _, P0) :-
    P0 < P.
validate(fy, P, _, P0) :-
    P0 =< P.
validate(fx, P, _, P0) :-
    P0 < P.

op_(P) -->
    state(
        s(
            Ts,
            [   xterm(_, P0, term(_), T0),
                xterm(atom, P1, xfx, A),
                xterm(_, P2, term(_), T2)
            |Ss],
            CsVs
        ),
        s(Ts, [xterm(compound, P1, term(left), T)|Ss], CsVs)
    ),
    { P1 =< P },
    % { P0 < P1, P2 < P1 },
    { validate(xfx, P1, _, P2, P0) }, !,
    { T =.. [A, T2, T0] }.
op_(P) -->
    state(
        s(
            Ts,
            [   xterm(_, P0, term(_), T0),
                xterm(atom, P1, yfx, A),
                xterm(_, P2, term(Ty), T2)
            |Ss],
            CsVs
        ),
        s(Ts, [xterm(compound, P1, term(left), T)|Ss], CsVs)
    ),
    { P1 =< P },
    % { P0 < P1, P2 < P1 }, % TODO: Incomplete.
    { validate(yfx, P1, Ty, P2, P0) }, !,
    { T =.. [A, T2, T0] }.
op_(P) -->
    state(
        s(
            Ts,
            [   xterm(_, P0, term(_), T0),
                xterm(atom, P1, xfy, A),
                xterm(_, P2, term(_), T2)
            |Ss],
            CsVs
        ),
        s(Ts, [xterm(compound, P1, term(right), T)|Ss], CsVs)
    ),
    { P1 < P },
    % { P0 =< P1, P2 < P1 },
    { validate(xfy, P1, _, P2, P0) }, !,
    { T =.. [A, T2, T0] }.
op_(_) -->
    state(
        s(Ts, [xterm(atom, P0, yf, A), xterm(_, P1, term(Ty), T1)|Ss], CsVs),
        s(Ts, [xterm(_, P0, term(left), T)|Ss], CsVs)
    ),
    % { P1 < P0 }, % TODO: Incomplete.
    { validate(yf, P0, Ty, P1) }, !,
    { T =.. [A, T1] }.
op_(_) -->
    state(
        s(Ts, [xterm(atom, P0, xf, A), xterm(_, P1, term(_), T1)|Ss], CsVs),
        s(Ts, [xterm(compound, P0, term(left), T)|Ss], CsVs)
    ),
    % { P1 < P0 },
    { validate(xf, P0, _, P1) }, !,
    { T =.. [A, T1] }.
op_(P) -->
    state(
        s(Ts, [xterm(_, P0, term(_), T0), xterm(atom, P1, fy, A)|Ss], CsVs),
        s(Ts, [xterm(compound, P1, term(right), T)|Ss], CsVs)
    ),
    { P1 < P },
    % { P0 =< P1 },
    { validate(fy, P1, _, P0) }, !,
    { T =.. [A, T0] }.
op_(P) -->
    state(
        s(Ts, [xterm(_, P0, term(_), T0), xterm(atom, P1, fx, A)|Ss], CsVs),
        s(Ts, [xterm(compound, P1, term(left), T)|Ss], CsVs)
    ),
    { P1 =< P },
    % { P0 < P1 },
    { validate(fx, P1, _, P0) }, !,
    { T =.. [A, T0] }.

reduce(_) --> state(s(_, [], _)), !.
reduce(_) --> state(s(_, [_], _)), !.
reduce(P) --> op_(P), !, reduce(P).
reduce(_) --> [].

variable("_", CsVs, _, CsVs) :- !.
variable(Cs, CsVs, V, CsVs) :-
    member(Cs-V, CsVs), !.
variable(Cs, CsVs, V, [Cs-V|CsVs]).


shift_name(A, []) -->
    state(s(Ts, Ss, CsVs), s(Ts, [xterm(atom, 0, term(right), A)|Ss], CsVs)).
shift_name(A, [op(P, S, A)]) --> !,
    reduce(P),
    state(s(Ts, Ss, CsVs), s(Ts, [xterm(atom, P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    lookahead(open_ct), !,
    { member(op(P, S, A), Ops), \+ member(S, [fx, fy]) },
    reduce(P),
    state(s(Ts, Ss, CsVs), s(Ts, [xterm(atom, P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    state(s(_, [], _)),
    { member(op(P, S, A), Ops), member(S, [fx, fy]) }, !,
    state(s(Ts, Ss, CsVs), s(Ts, [xterm(atom, P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    { member(op(P, S, A), Ops), member(S, [xfx, xfy, yfx, xf, yf]) },
    reduce(P),
    state(s(_, [xterm(_, _, term(_), _)|_], _)), !,
    state(s(Ts, Ss, CsVs), s(Ts, [xterm(atom, P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    { member(op(P2, S2, A), Ops), member(S2, [xfx, xfy, yfx, xf, yf]) },
    reduce(P2),
    { member(op(P, S, A), Ops), member(S, [fx, fy]) }, !,
    state(s(Ts, Ss, CsVs), s(Ts, [xterm(atom, P, S, A)|Ss], CsVs)).


shift --> state(s([name(Cs)|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    {   atom_chars(A, Cs),
        findall(S-op(P, S, A), current_op(P, S, A), SOps0),
        sort(SOps0, SOps),
        pairs_keys_values(SOps, _, Ops)
    },
    shift_name(A, Ops).
shift -->
    state(
        s([variable(Cs)|Ts], Ss, CsVs0),
        s(Ts, [xterm(variable, 0, term(right), V)|Ss], CsVs)
    ), !,
    { variable(Cs, CsVs0, V, CsVs) }.
shift -->
    { member(S, [term(_), fy, fx]) },
    state(
        s([integer(Cs)|Ts], [xterm(atom, _, S, -)|Ss], CsVs),
        s(Ts, [xterm(number, 0, term(right), N)|Ss], CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([integer(Cs)|Ts], Ss, CsVs),
        s(Ts, [xterm(number, 0, term(right), N)|Ss], CsVs)
    ), !,
    { number_chars(N, Cs) }.
shift -->
    { member(S, [term(_), fy, fx]) },
    state(
        s([float_number(Cs)|Ts], [xterm(atom, _, S, -)|Ss], CsVs),
        s(Ts, [xterm(number, 0, term(right), N)|Ss], CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([float_number(Cs)|Ts], Ss, CsVs),
        s(Ts, [xterm(number, 0, term(right), N)|Ss], CsVs)), !,
    { number_chars(N, Cs) }.
shift -->
    state(
        s([open|Ts], Ss, CsVs),
        s(Ts, [xterm(open, 1300, delimiter)|Ss], CsVs)
    ), !.
shift -->
    state(
        s([open_ct|Ts], Ss, CsVs),
        s(Ts, [xterm(open_ct, 1300, delimiter)|Ss], CsVs)
    ), !.
shift -->
    state(s([close|Ts], Ss, CsVs), s(Ts, Ss, CsVs)),
    reduce_term, !.
shift -->
    state(s([close|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    reduce_brackets.
shift -->
    state(
        s([open_list|Ts], Ss, CsVs),
        s(Ts, [xterm(open_list, 1300, delimiter)|Ss], CsVs)
    ), !.
shift -->
    state(s([close_list|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    reduce_list.
shift -->
    state(
        s([open_curly|Ts], Ss, CsVs),
        s(Ts, [xterm(open_curly, 1300, delimiter)|Ss], CsVs)
    ), !.
shift -->
    state(s([close_curly|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    reduce_curly.
shift -->
    lookahead(ht_sep), !,
    reduce(1000),
    state(
        s([ht_sep|Ts], Ss, CsVs),
        s(Ts, [xterm(ht_sep, 1000, delimiter)|Ss], CsVs)
    ).
shift -->
    lookahead(comma), !,
    reduce(1000),
    state(s([comma|Ts], Ss, CsVs), s(Ts, [xterm(atom, 1000, xfy, ',')|Ss], CsVs)).


read_term -->
    lookahead(end), !,
    print("End"),
    reduce(1400),
    accept.
read_term -->
    lookahead(T), { T \= end },
    print,
    shift, read_term.

parse(Cs, Ss0, S) :-
    phrase(lexer:read_term(Ts), Cs),
    Ss0 = [s(Ts, [], [])|_],
    phrase(parser:read_term, Ss0, [S]).

accept --> state(s([end], [_], _)), !.
accept -->
    print("End"), { false }.
    % { throw(error(reduction(incomplete), read_term//0)) }.

lookahead(T) --> state(s([T|_], _, _)).


% TODO: Improve this.
list(Ts) --> [xterm(atom, 1000, xfy, ','), xterm(_, _, _, T)], !,
    list(Ts0),
    { append(Ts0, [T], Ts) }.
list(Ts) -->
    [xterm(_, _, _, T0), xterm(atom, 1000, xfy, ','), xterm(_, _, _, T1)], !,
    list(Ts0),
    { append(Ts0, [T1, T0], Ts) }.
list(Ts) -->
    [xterm(_, _, _, T0), xterm(ht_sep, 1000, delimiter), xterm(_, _, _, T1)], !,
    list(Ts0),
    { append(Ts0, [T1|T0], Ts) }.
list([T]) --> [xterm(_, _, _, T), xterm(open_list, 1300, delimiter)].
list([]) --> [xterm(open_list, 1300, delimiter)].

reduce_list -->
    state(
        s(Ts, [xterm(open_list, 1300, delimiter)|Ss], CsVs),
        s(Ts, [xterm(atom, 0, term(right), [])|Ss], CsVs)
    ), !.
reduce_list -->
    reduce(1000),
    state(s(Ts, Ss0, CsVs), s(Ts, [xterm(compound, 0, term(right), T)|Ss], CsVs)),
    { once(phrase(list(T), Ss0, Ss)) }.

exp(T) --> [xterm(_, P, term(_), T)], { P < 1000 }.
exp(T) --> [xterm(atom, P, _, T)], { P > 0 }.

arg_list([T]) --> exp(T), [xterm(open_ct, 1300, delimiter)], !.
arg_list([T|Ts]) --> exp(T), [xterm(atom, 1000, xfy, ',')], !, arg_list(Ts).

reduce_term -->
    reduce(1000),
    state(
        s(Ts, Ss0, CsVs),
        s(Ts, [xterm(compound, 0, term(right), T)|Ss], CsVs)
    ),
    {   phrase(arg_list(RevAs), Ss0, [xterm(atom, _, _, A)|Ss]),
        reverse(RevAs, As),
        T =.. [A|As]
    }.

reduce_brackets -->
    reduce(1300),
    { member(D, [open, open_ct]) },
    state(
        s(Ts, [xterm(Ty, _, _, T), xterm(D, 1300, delimiter)|Ss], CsVs),
        s(Ts, [xterm(Ty, 0, term(right), T)|Ss], CsVs)
    ), !.

reduce_curly -->
    state(
        s(Ts, [xterm(open_curly, 1300, delimiter)|Ss], CsVs),
        s(Ts, [xterm(atom, 0, term(right), {})|Ss], CsVs)
    ), !.
reduce_curly -->
    reduce(1300),
    state(
        s(Ts, [xterm(_, _, _, T), xterm(open_curly, 1300, delimiter)|Ss], CsVs),
        s(Ts, [xterm(compound, 0, term(right), {T})|Ss], CsVs)
    ), !.
