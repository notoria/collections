:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pairs), [pairs_keys_values/3]).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0, S].

print --> state(s(Ts, Ss, CsVs)), { format("~q ~q ~q\n", [Ts, Ss, CsVs]) }.
print(Cs) -->
    state(s(Ts, Ss, CsVs)),
    { format("~s ~q ~q ~q\n", [Cs, Ts, Ss, CsVs]) }.

push(T) --> state(s(Ts, Ss, CsVs), s(Ts, [T|Ss], CsVs)).
pop(T) --> state(s(Ts, [T|Ss], CsVs), s(Ts, Ss, CsVs)).

op_(P) -->
    state(
        s(Ts, [term(P0, T0), op(P1, xfx, A), term(P2, T2)|Ss], CsVs),
        s(Ts, [term(P1, T)|Ss], CsVs)
    ),
    % TODO: Lterm.
    { P1 =< P },
    { P0 < P1, P2 < P1 },
    { T =.. [A, T2, T0] }.
op_(P) -->
    state(
        s(Ts, [term(P0, T0), op(P1, yfx, A), term(P2, T2)|Ss], CsVs),
        s(Ts, [term(P1, T)|Ss], CsVs)
    ),
    % TODO: Lterm.
    { P1 =< P },
    { P0 < P1, P2 < P1 }, % TODO: Incomplete.
    { T =.. [A, T2, T0] }.
op_(P) -->
    state(
        s(Ts, [term(P0, T0), op(P1, xfy, A), term(P2, T2)|Ss], CsVs),
        s(Ts, [term(P1, T)|Ss], CsVs)
    ),
    { P1 < P },
    { P0 =< P1, P2 < P1 },
    { T =.. [A, T2, T0] }.
op_(_) -->
    state(
        s(Ts, [op(P0, yf, A), term(P1, T1)|Ss], CsVs),
        s(Ts, [term(P0, T)|Ss], CsVs)
    ),
    % TODO: Lterm.
    { P1 < P0 }, % TODO: Incomplete.
    { T =.. [A, T1] }.
op_(_) -->
    state(
        s(Ts, [op(P0, xf, A), term(P1, T1)|Ss], CsVs),
        s(Ts, [term(P0, T)|Ss], CsVs)
    ),
    % TODO: Lterm.
    { P1 < P0 },
    { T =.. [A, T1] }.
op_(P) -->
    state(
        s(Ts, [term(P0, T0), op(P1, fy, A)|Ss], CsVs),
        s(Ts, [term(P1, T)|Ss], CsVs)
    ),
    { P1 < P },
    { P0 =< P1 },
    { T =.. [A, T0] }.
op_(P) -->
    state(
        s(Ts, [term(P0, T0), op(P1, fx, A)|Ss], CsVs),
        s(Ts, [term(P1, T)|Ss], CsVs)
    ),
    % TODO: Lterm.
    { P1 =< P },
    { P0 < P1 },
    { T =.. [A, T0] }.

reduce(_) --> state(s(_, [], _)), !.
reduce(_) --> state(s(_, [_], _)), !.
reduce(P) --> op_(P), !, reduce(P).
reduce(_) --> [].

variable("_", CsVs, _, CsVs) :- !.
variable(Cs, CsVs, V, CsVs) :-
    member(Cs-V, CsVs), !.
variable(Cs, CsVs, V, [Cs-V|CsVs]).


shift_name(A, []) --> state(s(Ts, Ss, CsVs), s(Ts, [term(0, A)|Ss], CsVs)).
shift_name(A, [op(P, S, A)]) --> !,
    reduce(P),
    state(s(Ts, Ss, CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    lookahead(open_ct), !,
    { member(op(P, S, A), Ops), \+ member(S, [fx, fy]) },
    reduce(P),
    state(s(Ts, Ss, CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    state(s(_, [], _)),
    { member(op(P, S, A), Ops), member(S, [fx, fy]) }, !,
    state(s(Ts, Ss, CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    { member(op(P, S, A), Ops), member(S, [xfx, xfy, yfx, xf, yf]) },
    reduce(P),
    state(s(_, [term(_, _)|_], _)), !,
    state(s(Ts, Ss, CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)).
shift_name(A, [op(P0, S0, A), op(P1, S1, A)]) -->
    { Ops = [op(P0, S0, A), op(P1, S1, A)] },
    { member(op(P2, S2, A), Ops), member(S2, [xfx, xfy, yfx, xf, yf]) },
    reduce(P2),
    { member(op(P, S, A), Ops), member(S, [fx, fy]) }, !,
    state(s(Ts, Ss, CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)).


shift_token --> state(s([name(Cs)|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    {   atom_chars(A, Cs),
        findall(S-op(P, S, A), current_op(P, S, A), SOps0),
        sort(SOps0, SOps),
        pairs_keys_values(SOps, _, Ops)
    },
    shift_name(A, Ops).
shift_token -->
    state(s([variable(Cs)|Ts], Ss, CsVs0), s(Ts, [term(0, V)|Ss], CsVs)), !,
    { variable(Cs, CsVs0, V, CsVs) }.
shift_token -->
    % TODO: Handle negative sign.
    state(s([integer(Cs)|Ts], Ss, CsVs), s(Ts, [term(0, N)|Ss], CsVs)), !,
    { number_chars(N, Cs) }.
shift_token -->
    % TODO: Handle negative sign.
    state(s([float_number(Cs)|Ts], Ss, CsVs), s(Ts, [term(0, N)|Ss], CsVs)), !,
    { number_chars(N, Cs) }.
shift_token -->
    state(s([open|Ts], Ss, CsVs), s(Ts, [delimiter(1300, open)|Ss], CsVs)), !.
shift_token -->
    state(
        s([open_ct|Ts], Ss, CsVs),
        s(Ts, [delimiter(1300, open_ct)|Ss], CsVs)
    ), !.
shift_token -->
    state(s([close|Ts], Ss, CsVs), s(Ts, Ss, CsVs)),
    reduce_term, !.
shift_token -->
    state(s([close|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    reduce_brackets.
shift_token -->
    state(
        s([open_list|Ts], Ss, CsVs),
        s(Ts, [delimiter(1300, open_list)|Ss], CsVs)
    ), !.
shift_token -->
    state(s([close_list|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    reduce_list.
shift_token -->
    state(
        s([open_curly|Ts], Ss, CsVs),
        s(Ts, [delimiter(1300, open_curly)|Ss], CsVs)
    ), !.
shift_token -->
    state(s([close_curly|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !,
    reduce_curly.
shift_token -->
    lookahead(ht_sep), !,
    reduce(1000),
    state(s([ht_sep|Ts], Ss, CsVs), s(Ts, [delimiter(1000, ht_sep)|Ss], CsVs)).
shift_token -->
    lookahead(comma), !,
    reduce(1000),
    state(s([comma|Ts], Ss, CsVs), s(Ts, [op(1000, xfy, ',')|Ss], CsVs)).
% shift_token -->
%     state(s([eof|_], _, _)), !,
%     { throw(error(reduction(eof), shift_token//0)) },
%     reduce(1400),
%     state(s([eof|Ts], Ss, CsVs), s(Ts, [delimiter(1400)|Ss], CsVs)).
% shift_token -->
%     state(s([end|Ts], Ss, CsVs), s(Ts, Ss, CsVs)), !.

read_term -->
    lookahead(end), !,
    print("End"),
    reduce(1400),
    accept.
read_term -->
    lookahead(T), { T \= end },
    shift_token, read_term.

parse(Cs, Ss0, S) :-
    phrase(lexer:read_term(Ts), Cs),
    Ss0 = [s(Ts, [], [])|_],
    phrase(parser:read_term, Ss0, [S]).

accept --> state(s([end], [_], _)), !.
accept -->
    print("End"), { false }.
    % { throw(error(reduction(incomplete), read_term//0)) }.

lookahead(T) --> state(s([T|_], _, _)).


% list([]) --> [delimiter(_, open_list)].
% list([T|Ts]) --> [term(_, T)], !, list(Ts).
% list([T|Ts]) --> [op(_, _, ',')], !, list([T|Ts]).
% list([T|Ts]) --> [delimiter(_, ht_sep)], !, list([T|Ts]).
% TODO: Improve this.
list(Ts) --> [term(_, T0), op(_, _, ','), term(_, T1)], !, list(Ts0),
    { append(Ts0, [T1, T0], Ts) }.
list(Ts) --> [op(_, _, ','), term(_, T)], !, list(Ts0),
    { append(Ts0, [T], Ts) }.
list(Ts) --> [term(_, T0), delimiter(_, ht_sep), term(_, T1)], list(Ts0),
    { append(Ts0, [T1|T0], Ts) }.
list([T]) --> [term(_, T), delimiter(_, open_list)].
list([]) --> [delimiter(_, open_list)].

reduce_list -->
    state(
        s(Ts, [delimiter(_, open_list)|Ss], CsVs),
        s(Ts, [term(0, [])|Ss], CsVs)
    ), !.
reduce_list -->
    reduce(1000),
    state(s(Ts, Ss0, CsVs), s(Ts, [term(0, T)|Ss], CsVs)),
    { phrase(list(T), Ss0, Ss) }.

% arg_list([]) --> [delimiter(_, open_ct)].
% arg_list([term(P, T)|Ts]) --> [term(P, T)], !, arg_list(Ts).
% arg_list([op(P, S, ',')|Ts]) --> [op(P, S, ',')], !, arg_list(Ts).
arg_list([]) --> [delimiter(_, open_ct)].
arg_list([T|Ts]) --> [term(_, T)], !, arg_list(Ts).
arg_list([T|Ts]) --> [op(_, _, ',')], !, arg_list([T|Ts]).

reduce_term -->
    reduce(1000),
    state(s(Ts, Ss0, CsVs), s(Ts, [term(0, T)|Ss], CsVs)),
    % term_type: atom, number, variable, compound.
    % ex_specifier: term(right), term(left), delimiter, xfx, xfy, yfx, fx, fy, yf, xf.
    %
    % term_type priority ex_specifier term
    %
    % term(TermType, T)
    % term(atom(none), A)
    % term(atom(op(P, S)), A)
    % term(variable, V)
    % term(number(integer), N)
    % term(number(float), F)
    % term(compound, T)
    {   phrase(arg_list(RevAs), Ss0, [term(_, A)|Ss]),
        reverse(RevAs, As),
        T =.. [A|As]
    }.

reduce_brackets -->
    reduce(1300),
    { member(D, [open, open_ct]) },
    state(
        s(Ts, [term(_, T), delimiter(_, D)|Ss], CsVs),
        s(Ts, [term(0, T)|Ss], CsVs)
    ), !.

reduce_curly -->
    state(
        s(Ts, [delimiter(_, open_curly)|Ss], CsVs),
        s(Ts, [term(0, {})|Ss], CsVs)
    ), !.
reduce_curly -->
    reduce(1300),
    state(
        s(Ts, [term(_, T), delimiter(_, open_curly)|Ss], CsVs),
        s(Ts, [term(0, {T})|Ss], CsVs)
    ), !.
