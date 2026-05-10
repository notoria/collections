state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

variable("_", CsVs, _, CsVs) :- !.
variable(Cs, CsVs, V, CsVs) :-
    member(Cs-V, CsVs), !.
variable(Cs, CsVs, V, [Cs-V|CsVs]).

lookahead(T) --> state(s([T|_], _, _)).

accept --> state(s([end], [term(_, _)], _)).
reduce(term(0)) -->
    state(s(Ts, [integer(Cs)|Ss], CsVs), s(Ts, [term(1-0, N)|Ss], CsVs)),
    { number_chars(N, Cs) }.
reduce(term(1)) -->
    state(
        s(Ts, [integer(Cs), name("-")|Ss], CsVs),
        s(Ts, [term(1-0, N)|Ss], CsVs)
    ),
    { number_chars(N, [-|Cs]) }.
reduce(term(2)) -->
    state(s(Ts, [float_number(Cs)|Ss], CsVs), s(Ts, [term(1-0, N)|Ss], CsVs)),
    { number_chars(N, Cs) }.
reduce(term(3)) -->
    state(
        s(Ts, [float_number(Cs), name("-")|Ss], CsVs),
        s(Ts, [term(1-0, N)|Ss], CsVs)
    ),
    { number_chars(N, [-|Cs]) }.
reduce(term(4)) -->
    state(s(Ts, [variable(Cs)|Ss], CsVs0), s(Ts, [term(1-0, V)|Ss], CsVs)),
    { variable(Cs, CsVs0, V, CsVs) }.
reduce(term(5)) -->
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [term(1202-1201, A)|Ss], CsVs)),
    { once(current_op(_, _, A)) }.
reduce(term(6)) -->
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [term(1-0, A)|Ss], CsVs)),
    { \+ current_op(_, _, A) }.
reduce(term(7)) -->
    state(
        s(Ts, [close, arg_list(As, []), open_ct, atom(A)|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ),
    { T =.. [A|As] }.
reduce(term(8)) -->
    state(
        s(Ts, [close, term(_-P, T), open|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ),
    { P =< 1201 }.
reduce(term(9)) -->
    state(
        s(Ts, [close, term(_-P, T), open_ct|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ),
    { P =< 1201 }.
reduce(term(10)) -->
    state(
        s(Ts, [close_list, items(T), open_list|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ).
reduce(term(11)) -->
    state(
        s(Ts, [close_curly, term(_, T), open_curly|Ss], CsVs),
        s(Ts, [term(1-0, {T})|Ss], CsVs)
    ).
reduce(term(12)) -->
    state(
        s(Ts, [term(_-P1, T1), op(P, xfy, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, P1 =< P, T =.. [Op, T0, T1], L is P + 1 }.
reduce(term(13)) -->
    state(
        s(Ts, [term(_-P0, T0), op(P, fy, Op)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 =< P, T =.. [Op, T0], L is P + 1 }.
reduce(term(14)) -->
    state(
        s(Ts, [term(_-P1, T1), op(P, xfx, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, P1 < P, T =.. [Op, T0, T1], L = P }.
reduce(term(15)) -->
    state(
        s(Ts, [term(_-P1, T1), op(P, yfx, Op), term(L0-_, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { L0 =< P, P1 < P, T =.. [Op, T0, T1], L = P }.
reduce(term(16)) -->
    state(
        s(Ts, [op(P, yf, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 =< P, T =.. [Op, T0], L = P }.
reduce(term(17)) -->
    state(
        s(Ts, [op(P, xf, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, T =.. [Op, T0], L = P }.
reduce(term(18)) -->
    state(
        s(Ts, [term(_-P0, T0), op(P, fx, Op)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, T =.. [Op, T0], L = P }.

reduce(op(xfy)) -->
    state(s(Ts, [comma|Ss], CsVs), s(Ts, [op(1000, xfy, ',')|Ss], CsVs)).
reduce(op(S)) -->
    { member(S, [xfy, xfx, yfx, xf, yf]) },
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)),
    { current_op(P, S, A) }.
reduce(op(S)) -->
    lookahead(T),
    { T \= open_ct },
    { member(S, [fx, fy]) },
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)),
    { current_op(P, S, A) }.

reduce(atom(0)) -->
    state(s(_, [name("-")|_], _)),
    lookahead(T),
    { member(T, [integer(_), float_number(_)]) }, !, { false }.
reduce(atom(0)) -->
    state(s(Ts, [name(Cs)|Ss], CsVs), s(Ts, [atom(A)|Ss], CsVs)),
    { atom_chars(A, Cs) }.
reduce(atom(1)) -->
    state(s(Ts, [close_list, open_list|Ss], CsVs), s(Ts, [atom([])|Ss], CsVs)).
reduce(atom(2)) -->
    state(
        s(Ts, [close_curly, open_curly|Ss], CsVs),
        s(Ts, [atom({})|Ss], CsVs)
    ).

reduce(arg_list(0)) -->
    state(
        s(Ts, [arg(T), comma, arg_list(As0, [T|As])|Ss], CsVs),
        s(Ts, [arg_list(As0, As)|Ss], CsVs)
    ).
reduce(arg_list(1)) -->
    state(s(Ts, [arg(T)|Ss], CsVs), s(Ts, [arg_list([T|As], As)|Ss], CsVs)).

reduce(arg(0)) -->
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [arg(A)|Ss], CsVs)),
    { once(current_op(_, _, A)) }.
reduce(arg(1)) -->
    state(s(Ts, [term(_-P, T)|Ss], CsVs), s(Ts, [arg(T)|Ss], CsVs)),
    { P < 1000 }.

reduce(items(0)) -->
    state(
        s(Ts, [items(Is), comma, arg(T)|Ss], CsVs),
        s(Ts, [items([T|Is])|Ss], CsVs)
    ).
reduce(items(1)) -->
    state(
        s(Ts, [arg(T1), ht_sep, arg(T0)|Ss], CsVs),
        s(Ts, [items([T0, T1])|Ss], CsVs)
    ).
reduce(items(2)) -->
    state(
        s(Ts, [arg(T)|Ss], CsVs),
        s(Ts, [items([T])|Ss], CsVs)
    ).

shift(T) --> state(s([T|Ts], Ss, CsVs), s(Ts, [T|Ss], CsVs)).

print --> state(s(Ts, Ss, CsVs)), { format("~q ~q ~q\n", [Ts, Ss, CsVs]) }.
print(Cs) -->
    state(s(Ts, Ss, CsVs)), { format("~s: ~q ~q ~q\n", [Cs, Ts, Ss, CsVs]) }.

parser(Cs, Ts, S, T) :-
    phrase(lexer:read_term(Ts), Cs),
    phrase(s0, [s(Ts, [], [])], [S]),
    s(_, [term(_, T)], _) = S.

s0 --> s0(end), print("accept"), accept.

% Term.
s0(LA) --> shift(integer(_)), s0_0(LA).
s0(LA) --> shift(float_number(_)), s0_1(LA).
s0(LA) --> shift(name(_)), s0_2(LA).
s0(LA) --> shift(variable(_)), s0_3(LA).
s0(LA) --> shift(open), s0(close), shift(close), s0_4(LA).
s0(LA) --> shift(open_ct), s0(close), shift(close), s0_5(LA).
s0(LA) --> shift(open_list), s0_6(LA).
s0(LA) --> shift(open_curly), s0_7(LA).

% term --> [integer(_)], @. % LA
s0_0(LA) --> lookahead(LA), reduce(term(0)).

% term --> [float_number(_)], @. % LA
s0_1(LA) --> lookahead(LA), reduce(term(2)).

% term --> [name("-")], @, [integer(_)]. % LA
s0_2(LA) --> state(s(_, [name("-")|_], _)), shift(integer(_)), s0_2_0(LA).
% term --> [name("-")], @, [float_numberr(_)]. % LA
s0_2(LA) --> state(s(_, [name("-")|_], _)), shift(float_number(_)), s0_2_1(LA).
% atom --> [name(_)], @. % LA
s0_2(LA) --> lookahead(LA), reduce(atom(0)),
    % Term --> atom, @. % LA
    s0_2_2(LA).
s0_2(LA) -->
    % term --> atom, @, [open_ct], arg_list, [close].
    lookahead(open_ct), reduce(atom(0)),
    % term --> atom, [open_ct], @, arg_list, [close].
    shift(open_ct), s0_2_3(LA).
    % term --> atom, [open_ct], arg_list, [close], @. % LA
    % shift(close), s0_2_4(LA).

% term --> [variable(_)], @. % LA
s0_3(LA) --> lookahead(LA), reduce(term(4)).
% term --> [open], term, [close], @. % LA
s0_4(LA) --> lookahead(LA), reduce(term(8)).
% term --> [open_ct], term, [close], @. % LA
s0_5(LA) --> lookahead(LA), reduce(term(9)).

% term --> [name("-")], [integer(_)], @. % LA
s0_2_0(LA) --> lookahead(LA), reduce(term(1)).
% term --> [name("-")], [float_number(_)], @. % LA
s0_2_1(LA) --> lookahead(LA), reduce(term(3)).

% % term --> atom, @. % LA %% The atom is an operator.
% s0_2_2(LA) --> lookahead(LA), reduce(term(5)).
% % term --> atom, @. % LA %% The atom is not an operator.
% s0_2_2(LA) --> lookahead(LA), reduce(term(6)).
s0_2_2(LA) --> lookahead(LA), { member(N, [5, 6]) }, reduce(term(N)).
% term --> atom, @, [open_ct], arg_list, [close]. % LA
%  --> arg_list, @. % LA
s0_2_3(LA) --> s0_2_3_0(_), reduce(arg_list(1)), s0_2_3_1(LA).

s0_2_3_0(LA) --> shift(integer(_)), s0_0(LA), s0_2_3_0_0(LA).
s0_2_3_0(LA) --> shift(float_number(_)), s0_1(LA), s0_2_3_0_0(LA).
s0_2_3_0(LA) --> shift(name(_)), s0_2_3_0_1(LA).
s0_2_3_0(LA) --> shift(variable(_)), s0_3(LA), s0_2_3_0_0(LA).
s0_2_3_0(LA) --> shift(open), s0(close), shift(close), s0_4(LA), s0_2_3_0_0(LA).
s0_2_3_0(LA) --> shift(open_ct), s0(close), shift(close), s0_5(LA), s0_2_3_0_0(LA).
s0_2_3_0(LA) --> shift(open_list), s0_6(LA), s0_2_3_0_0(LA).
s0_2_3_0(LA) --> shift(open_curly), s0_7(LA), s0_2_3_0_0(LA).

s0_2_3_1(LA) --> shift(close), lookahead(LA), reduce(term(7)).
s0_2_3_1(LA) --> shift(comma), s0_2_3_0(_), reduce(arg_list(0)), s0_2_3_1(LA).

s0_2_3_0_0(LA) --> lookahead(LA), reduce(arg(1)).

s0_2_3_0_1(LA) -->
    shift(integer(_)), lookahead(LA), s0_2_0(LA), s0_2_3_0_0(LA).
s0_2_3_0_1(LA) -->
    shift(float_number(_)), lookahead(LA), s0_2_1(LA), s0_2_3_0_0(LA).
s0_2_3_0_1(LA) -->
    lookahead(LA), { LA \= open_ct }, reduce(atom(0)),
    s0_2_2(LA),
    s0_2_3_0_0(LA).
s0_2_3_0_1(LA) -->
    lookahead(open_ct), reduce(atom(0)),
    % term --> atom, [open_ct], @, arg_list, [close]. % LA
    shift(open_ct), s0_2_3(LA),
    % arg --> term, @. % LA
    s0_2_3_0_0(LA).

/*
s0_2_3(LA) --> { false }, shift(integer(_)), s0_0(LA), s0_2_3_1(LA), s0_2_3_2(LA).
s0_2_3(LA) --> shift(integer(_)), s0_2_3_1_(LA).
s0_2_3(LA) -->
    { false },
    shift(integer(_)), s0_0(comma), s0_2_3_1(comma), s0_2_3_2(comma),
    shift(comma), s0_2_3(LA).
%  --> arg_list, [comma], arg, @. % LA
s0_2_3(LA) --> s0_2_3_1(LA).

s0_2_4(LA) --> lookahead(LA), reduce(term(7)).

s0_2_3_0(_LA) --> { false }.
s0_2_3_1(LA) --> lookahead(LA), reduce(arg(1)).
% my_arg_list --> arg_list, @. % LA
% arg_list --> arg, @. % LA
s0_2_3_1_(LA) --> s0_0(LA), s0_2_3_1(LA), s0_2_3_2(LA).
s0_2_3_1_(LA) -->
    s0_0(comma), s0_2_3_1(comma), s0_2_3_2(comma),
    shift(comma), s0_2_3(LA).
    % s0_2_3(comma), shift(comma), s0_2_3(LA). % Not possible.
% arg_list --> arg_list, @, [comma], arg. % LA.
s0_2_3_2(LA) --> lookahead(LA), reduce(arg_list(0)).
% arg_list --> arg, @. % LA.
s0_2_3_2(LA) --> lookahead(LA), reduce(arg_list(1)).
% */

% my_arg_list --> arg_list, @, [close]. % LA
% arg_list --> arg_list, @, [comma], arg. % LA







s0_2_2_1(LA) --> print, lookahead(LA), reduce(term(7)).

% my_arg_list --> @, arg_list, [close].
% arg_list --> @, arg_list, [comma], arg. % close
% arg_list --> @, arg. % close
% arg_list --> @, arg_list, [comma], arg. % comma
% arg_list --> @, arg. % comma
% arg --> @, atom. % close
% arg --> @, term. % close
% arg --> @, atom. % comma
% arg --> @, term. % comma

% arg_list --> arg, @. % close
% arg_list --> arg, @. % comma

% my_arg_list --> arg_list, @, [close].
% arg_list --> arg_list, @, [comma], arg. % close
% arg_list --> arg_list, @, [comma], arg. % comma



% arg_list --> @, arg_list, [comma], arg. % LA
% arg_list --> @, arg. % LA
% arg --> @, atom. % LA %% If the atom is an operator.
% arg --> @, term. % LA
s0_2_2_0(LA) --> shift(integer(_)), s0_0(LA), s0_2_2_0_1(LA), s0_2_2_0_3(LA).
s0_2_2_0(LA) --> shift(float_number(_)), s0_1(LA), s0_2_2_0_1(LA), s0_2_2_0_3(LA).
s0_2_2_0(LA) --> shift(name(_)), s0_2_2_0_0(LA), s0_2_2_0_3(LA).
s0_2_2_0(LA) --> shift(variable(_)), s0_3(LA), s0_2_2_0_1(LA), s0_2_2_0_3(LA).
s0_2_2_0(LA) --> shift(open), s0(close), shift(close), s0_4(LA), s0_2_2_0_1(LA), s0_2_2_0_3(LA).
s0_2_2_0(LA) --> shift(open_ct), s0(close), shift(close), s0_5(LA), s0_2_2_0_1(LA), s0_2_2_0_3(LA).
s0_2_2_0(LA) --> shift(open_list), s0_6(LA), s0_2_2_0_1(LA), s0_2_2_0_3(LA).
s0_2_2_0(LA) --> shift(open_curly), s0_7(LA), s0_2_2_0_1(LA), s0_2_2_0_3(LA).

% arg --> @, term. % LA
% term --> [name("-"), integer(_)]. % LA
s0_2_2_0_0(LA) -->
    state(s(_, [name("-")|_], _)),
    shift(integer(_)), s0_2_0(LA), s0_2_2_0_1(LA).
% term --> [name("-"), float_number(_)]. % LA
s0_2_2_0_0(LA) -->
    state(s(_, [name("-")|_], _)),
    shift(float_number(_)), s0_2_0(LA), s0_2_2_0_1(LA).
% arg --> atom, @. % LA %% The atom is an operator.
s0_2_2_0_0(LA) --> lookahead(LA), reduce(atom(0)), print, s0_2_2_0_0_0(LA).
s0_2_2_0_0_0(LA) --> lookahead(LA), reduce(arg(0)).
s0_2_2_0_0_0(LA) --> print, lookahead(LA), reduce(term(6)), lookahead(LA), reduce(arg(1)).
% term --> atom, @, [open_ct], arg_list, [close]. % LA
s0_2_2_0_0_0(LA) -->
    shift(open_ct), s0_2_2_0([close]), shift(close), s0_2_2_1(LA), s0_2_2_0_1(LA).
% arg --> term, @. % LA
s0_2_2_0_1(LA) --> lookahead(LA), reduce(arg(1)).

s0_2_2_0_3(LA) --> lookahead(LA), reduce(arg_list(1)).
s0_2_2_0_3(_LA) --> lookahead(comma), reduce(arg_list(1)).

